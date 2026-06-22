global with sharing class GetObjectFieldsAction {

    global class Request {
        @InvocableVariable(label='Object Name' required=true)
        global String objectName;

        @InvocableVariable(label='Field Type Filter (comma-separated, e.g. text,picklist,reference)')
        global String fieldTypeFilter;

        @InvocableVariable(label='Custom Fields Only')
        global Boolean customOnly;

        @InvocableVariable(label='Required Fields Only')
        global Boolean requiredOnly;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Object Fields'
        description='Get fields on an object filtered by type, custom flag, or required flag'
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

                Set<String> typeFilter = new Set<String>();
                if (String.isNotBlank(req.fieldTypeFilter)) {
                    for (String t : req.fieldTypeFilter.split(',')) {
                        typeFilter.add(t.trim().toLowerCase());
                    }
                }

                Schema.DescribeSObjectResult describe = objType.getDescribe();
                List<Map<String, Object>> fields = new List<Map<String, Object>>();

                for (Schema.SObjectField f : describe.fields.getMap().values()) {
                    Schema.DescribeFieldResult fd = f.getDescribe();
                    String ftype = fd.getType().name().toLowerCase();

                    if (!typeFilter.isEmpty() && !typeFilter.contains(ftype)) continue;
                    if (req.customOnly == true && !fd.isCustom()) continue;
                    if (req.requiredOnly == true && fd.isNillable()) continue;

                    Map<String, Object> fieldData = new Map<String, Object>{
                        'name'       => fd.getName(),
                        'label'      => fd.getLabel(),
                        'type'       => ftype,
                        'length'     => fd.getLength(),
                        'required'   => !fd.isNillable(),
                        'unique'     => fd.isUnique(),
                        'custom'     => fd.isCustom(),
                        'updateable' => fd.isUpdateable(),
                        'createable' => fd.isCreateable()
                    };

                    if (ftype == 'picklist' || ftype == 'multipicklist') {
                        List<String> values = new List<String>();
                        for (Schema.PicklistEntry pe : fd.getPicklistValues()) {
                            if (pe.isActive()) values.add(pe.getValue());
                        }
                        fieldData.put('picklistValues', values);
                    }

                    if (ftype == 'reference') {
                        List<String> refs = new List<String>();
                        for (Schema.SObjectType refType : fd.getReferenceTo()) {
                            refs.add(String.valueOf(refType));
                        }
                        fieldData.put('referenceTo', refs);
                        fieldData.put('relationshipName', fd.getRelationshipName());
                    }

                    fields.add(fieldData);
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'     => true,
                    'objectName'  => req.objectName,
                    'field_count' => fields.size(),
                    'fields'      => fields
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
