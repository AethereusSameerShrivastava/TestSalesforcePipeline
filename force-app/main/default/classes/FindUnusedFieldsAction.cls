global with sharing class FindUnusedFieldsAction {

    global class Request {
        @InvocableVariable(label='Object Name' required=true)
        global String objectName;

        @InvocableVariable(label='Days Back for Activity Check')
        global Integer days;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Find Unused Fields'
        description='Find custom fields on an object that appear to be unused (null in recent records)'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Schema.SObjectType objType = Schema.getGlobalDescribe().get(req.objectName);
                if (objType == null) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'Object not found: ' + req.objectName
                    });
                    responses.add(res);
                    continue;
                }

                Integer d = (req.days != null && req.days > 0) ? req.days : 90;
                DateTime cutoff = System.now().addDays(-d);

                // Get custom fields only
                Schema.DescribeSObjectResult sdr = objType.getDescribe();
                List<String> customFieldNames = new List<String>();
                for (Schema.SObjectField f : sdr.fields.getMap().values()) {
                    Schema.DescribeFieldResult fd = f.getDescribe();
                    if (fd.isCustom() && fd.isAccessible() && !fd.getName().endsWith('__r')) {
                        customFieldNames.add(fd.getName());
                    }
                }

                if (customFieldNames.isEmpty()) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => true,
                        'message' => 'No custom fields found on ' + req.objectName,
                        'unused_fields' => new List<Object>()
                    });
                    responses.add(res);
                    continue;
                }

                // Sample recent records and check which fields are always null
                // Limit to 50 fields per query to avoid SOQL limits
                List<String> checkFields = new List<String>();
                Integer maxFields = Math.min(customFieldNames.size(), 50);
                for (Integer i = 0; i < maxFields; i++) { checkFields.add(customFieldNames[i]); }

                String q = 'SELECT ' + String.join(checkFields, ', ') +
                           ' FROM ' + req.objectName +
                           ' WHERE LastModifiedDate >= :cutoff LIMIT 200';

                List<SObject> records = Database.query(q);

                List<Map<String, Object>> unusedFields = new List<Map<String, Object>>();
                for (String fieldName : checkFields) {
                    Boolean hasValue = false;
                    for (SObject record : records) {
                        if (record.get(fieldName) != null) { hasValue = true; break; }
                    }
                    if (!hasValue) {
                        unusedFields.add(new Map<String, Object>{
                            'fieldName'    => fieldName,
                            'recordsSampled' => records.size(),
                            'allNull'      => true
                        });
                    }
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'        => true,
                    'objectName'     => req.objectName,
                    'days_checked'   => d,
                    'records_sampled'=> records.size(),
                    'fields_checked' => checkFields.size(),
                    'unused_fields'  => unusedFields,
                    'unused_count'   => unusedFields.size()
                });
            } catch (Exception e) {
                res.result = JSON.serialize(new Map<String, Object>{
                    'success' => false, 'error' => e.getMessage()
                });
            }
            responses.add(res);
        }
        return responses;
    }
}
