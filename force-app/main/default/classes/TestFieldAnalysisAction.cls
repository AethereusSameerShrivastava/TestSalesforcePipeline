global with sharing class TestFieldAnalysisAction {

    global class Request {
        @InvocableVariable(label='Object Name' required=true)
        global String objectName;

        @InvocableVariable(label='Field Name' required=true)
        global String fieldName;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Test Field Analysis'
        description='Test and validate a specific field - check existence, accessibility, type, and sample values'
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

                Schema.SObjectField field = objType.getDescribe().fields.getMap().get(req.fieldName);
                if (field == null) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'Field not found: ' + req.fieldName + ' on ' + req.objectName,
                        'hint'    => 'Field names are case-sensitive API names (e.g., MyField__c)'
                    });
                    responses.add(res);
                    continue;
                }

                Schema.DescribeFieldResult fd = field.getDescribe();
                Integer total     = Database.countQuery('SELECT COUNT() FROM ' + req.objectName);
                Integer populated = Database.countQuery(
                    'SELECT COUNT() FROM ' + req.objectName + ' WHERE ' + req.fieldName + ' != null'
                );

                // Get distinct values sample (for picklists / short text)
                List<Map<String, Object>> sampleValues = new List<Map<String, Object>>();
                String ftype = fd.getType().name();
                if (ftype == 'PICKLIST' || ftype == 'MULTIPICKLIST') {
                    for (Schema.PicklistEntry entry : fd.getPicklistValues()) {
                        sampleValues.add(new Map<String, Object>{
                            'value'  => entry.getValue(),
                            'label'  => entry.getLabel(),
                            'active' => entry.isActive()
                        });
                    }
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'         => true,
                    'objectName'      => req.objectName,
                    'fieldName'       => req.fieldName,
                    'label'           => fd.getLabel(),
                    'type'            => ftype,
                    'length'          => fd.getLength(),
                    'required'        => !fd.isNillable(),
                    'unique'          => fd.isUnique(),
                    'custom'          => fd.isCustom(),
                    'accessible'      => fd.isAccessible(),
                    'updateable'      => fd.isUpdateable(),
                    'externalId'      => fd.isExternalId(),
                    'total_records'   => total,
                    'populated_count' => populated,
                    'population_pct'  => total > 0 ? (populated * 100.0 / total).setScale(1) : 0,
                    'picklist_values' => sampleValues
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
