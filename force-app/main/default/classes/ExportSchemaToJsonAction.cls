global with sharing class ExportSchemaToJsonAction {

    global class Request {
        @InvocableVariable(label='Object Names (comma-separated, blank = all custom)')
        global String objectNames;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Export Schema To JSON'
        description='Export the full schema (fields, types, labels) for one or more Salesforce objects as JSON'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                List<String> targetObjects = new List<String>();
                if (String.isNotBlank(req.objectNames)) {
                    for (String n : req.objectNames.split(',')) targetObjects.add(n.trim());
                } else {
                    for (Schema.SObjectType t : Schema.getGlobalDescribe().values()) {
                        if (t.getDescribe().isCustom()) targetObjects.add(t.getDescribe().getName());
                    }
                }

                List<Map<String, Object>> schemas = new List<Map<String, Object>>();
                for (String objName : targetObjects) {
                    Schema.SObjectType objType = Schema.getGlobalDescribe().get(objName);
                    if (objType == null) continue;
                    Schema.DescribeSObjectResult d = objType.getDescribe();

                    List<Map<String, Object>> fields = new List<Map<String, Object>>();
                    for (Schema.SObjectField f : d.fields.getMap().values()) {
                        Schema.DescribeFieldResult fd = f.getDescribe();
                        fields.add(new Map<String, Object>{
                            'name'       => fd.getName(),
                            'label'      => fd.getLabel(),
                            'type'       => fd.getType().name(),
                            'length'     => fd.getLength(),
                            'precision'  => fd.getPrecision(),
                            'scale'      => fd.getScale(),
                            'required'   => !fd.isNillable(),
                            'unique'     => fd.isUnique(),
                            'custom'     => fd.isCustom(),
                            'externalId' => fd.isExternalId()
                        });
                    }
                    schemas.add(new Map<String, Object>{
                        'objectName'  => d.getName(),
                        'label'       => d.getLabel(),
                        'pluralLabel' => d.getLabelPlural(),
                        'isCustom'    => d.isCustom(),
                        'keyPrefix'   => d.getKeyPrefix(),
                        'fieldCount'  => fields.size(),
                        'fields'      => fields
                    });
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'      => true,
                    'total_objects'=> schemas.size(),
                    'schemas'      => schemas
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
