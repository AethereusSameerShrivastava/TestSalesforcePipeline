global with sharing class AnalyzeFieldUsageAction {

    global class Request {
        @InvocableVariable(label='Object Name' required=true)
        global String objectName;

        @InvocableVariable(label='Field Name' required=true)
        global String fieldName;

        @InvocableVariable(label='Days Back')
        global Integer days;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Analyze Field Usage'
        description='Analyze usage statistics and population rate for a specific field on a Salesforce object'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Integer d = (req.days != null && req.days > 0) ? req.days : 90;
                DateTime cutoff = System.now().addDays(-d);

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
                        'success' => false, 'error' => 'Field not found: ' + req.fieldName
                    });
                    responses.add(res);
                    continue;
                }

                Schema.DescribeFieldResult fd = field.getDescribe();
                Integer totalRecords     = Database.countQuery('SELECT COUNT() FROM ' + req.objectName);
                Integer populatedRecords = Database.countQuery(
                    'SELECT COUNT() FROM ' + req.objectName + ' WHERE ' + req.fieldName + ' != null'
                );
                Integer recentPopulated  = Database.countQuery(
                    'SELECT COUNT() FROM ' + req.objectName +
                    ' WHERE ' + req.fieldName + ' != null AND LastModifiedDate >= :cutoff'
                );

                Double populationRate = totalRecords > 0 ? (populatedRecords * 100.0 / totalRecords) : 0;

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'          => true,
                    'objectName'       => req.objectName,
                    'fieldName'        => req.fieldName,
                    'fieldLabel'       => fd.getLabel(),
                    'fieldType'        => fd.getType().name(),
                    'isCustom'         => fd.isCustom(),
                    'total_records'    => totalRecords,
                    'populated_count'  => populatedRecords,
                    'population_rate'  => Decimal.valueOf(populationRate).setScale(2),
                    'recent_updates'   => recentPopulated,
                    'days_analyzed'    => d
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
