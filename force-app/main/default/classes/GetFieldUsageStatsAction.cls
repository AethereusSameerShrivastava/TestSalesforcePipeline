global with sharing class GetFieldUsageStatsAction {

    global class Request {
        @InvocableVariable(label='Object Name' required=true)
        global String objectName;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Field Usage Stats'
        description='Get statistics about custom field population rates on a Salesforce object'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Schema.SObjectType objType = Schema.getGlobalDescribe().get(req.objectName);
                if (objType == null) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false, 'error' => 'Object not found: ' + req.objectName
                    });
                    responses.add(res);
                    continue;
                }

                Schema.DescribeSObjectResult sdr = objType.getDescribe();
                List<String> customFields = new List<String>();
                for (Schema.SObjectField f : sdr.fields.getMap().values()) {
                    Schema.DescribeFieldResult fd = f.getDescribe();
                    if (fd.isCustom() && fd.isAccessible()) customFields.add(fd.getName());
                }

                Integer totalRecords = Database.countQuery('SELECT COUNT() FROM ' + req.objectName);
                List<Map<String, Object>> stats = new List<Map<String, Object>>();

                // Check in batches of 10 to avoid SOQL length limits
                List<String> fieldsToCheck = new List<String>();
                Integer maxFields = Math.min(customFields.size(), 20);
                for (Integer i = 0; i < maxFields; i++) { fieldsToCheck.add(customFields[i]); }
                for (String fieldName : fieldsToCheck) {
                    Integer populated = Database.countQuery(
                        'SELECT COUNT() FROM ' + req.objectName + ' WHERE ' + fieldName + ' != null'
                    );
                    Double rate = totalRecords > 0 ? (populated * 100.0 / totalRecords) : 0;
                    stats.add(new Map<String, Object>{
                        'field'           => fieldName,
                        'populated_count' => populated,
                        'total_records'   => totalRecords,
                        'population_rate' => Decimal.valueOf(rate).setScale(2)
                    });
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'       => true,
                    'objectName'    => req.objectName,
                    'total_records' => totalRecords,
                    'fields_analyzed' => stats.size(),
                    'field_stats'   => stats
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
