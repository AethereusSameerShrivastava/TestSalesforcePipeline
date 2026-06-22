global with sharing class BulkOperationAction {

    global class Request {
        @InvocableVariable(label='Object Name' required=true)
        global String objectName;

        @InvocableVariable(label='Operation (insert/update/delete/upsert)' required=true)
        global String operation;

        @InvocableVariable(label='Records JSON' required=true)
        global String recordsJson;

        @InvocableVariable(label='External ID Field (for upsert)')
        global String externalIdField;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Bulk Operation'
        description='Perform bulk insert, update, delete, or upsert on Salesforce records using JSON input'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String op = req.operation.toLowerCase().trim();
                List<Object> rawRecords = (List<Object>) JSON.deserializeUntyped(req.recordsJson);

                Schema.SObjectType objType = Schema.getGlobalDescribe().get(req.objectName);
                if (objType == null) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false, 'error' => 'Object not found: ' + req.objectName
                    });
                    responses.add(res);
                    continue;
                }

                List<SObject> sObjects = new List<SObject>();
                for (Object raw : rawRecords) {
                    Map<String, Object> fieldMap = (Map<String, Object>) raw;
                    SObject sObj = objType.newSObject();
                    for (String field : fieldMap.keySet()) {
                        if (field != 'attributes') {
                            sObj.put(field, fieldMap.get(field));
                        }
                    }
                    sObjects.add(sObj);
                }

                List<Map<String, Object>> results = new List<Map<String, Object>>();
                Integer successCount = 0, failCount = 0;

                if (op == 'insert') {
                    List<Database.SaveResult> sr = Database.insert(sObjects, false);
                    for (Database.SaveResult r : sr) {
                        if (r.isSuccess()) { successCount++; }
                        else { failCount++; }
                        results.add(new Map<String, Object>{
                            'success' => r.isSuccess(),
                            'id'      => r.getId(),
                            'errors'  => r.isSuccess() ? null : r.getErrors()
                        });
                    }
                } else if (op == 'update') {
                    List<Database.SaveResult> sr = Database.update(sObjects, false);
                    for (Database.SaveResult r : sr) {
                        if (r.isSuccess()) successCount++; else failCount++;
                        results.add(new Map<String, Object>{
                            'success' => r.isSuccess(), 'id' => r.getId(),
                            'errors'  => r.isSuccess() ? null : r.getErrors()
                        });
                    }
                } else if (op == 'delete') {
                    List<Database.DeleteResult> dr = Database.delete(sObjects, false);
                    for (Database.DeleteResult r : dr) {
                        if (r.isSuccess()) successCount++; else failCount++;
                        results.add(new Map<String, Object>{
                            'success' => r.isSuccess(), 'id' => r.getId(),
                            'errors'  => r.isSuccess() ? null : r.getErrors()
                        });
                    }
                } else if (op == 'upsert') {
                    if (String.isBlank(req.externalIdField)) {
                        res.result = JSON.serialize(new Map<String, Object>{
                            'success' => false,
                            'error'   => 'externalIdField is required for upsert'
                        });
                        responses.add(res);
                        continue;
                    }
                    Schema.SObjectField extField = objType.getDescribe().fields.getMap().get(req.externalIdField);
                    List<Database.UpsertResult> ur = Database.upsert(sObjects, extField, false);
                    for (Database.UpsertResult r : ur) {
                        if (r.isSuccess()) successCount++; else failCount++;
                        results.add(new Map<String, Object>{
                            'success'  => r.isSuccess(), 'id' => r.getId(),
                            'created'  => r.isCreated(),
                            'errors'   => r.isSuccess() ? null : r.getErrors()
                        });
                    }
                } else {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'Invalid operation. Use: insert, update, delete, upsert'
                    });
                    responses.add(res);
                    continue;
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'          => failCount == 0,
                    'operation'        => op,
                    'objectName'       => req.objectName,
                    'total'            => sObjects.size(),
                    'success_count'    => successCount,
                    'fail_count'       => failCount,
                    'results'          => results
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
