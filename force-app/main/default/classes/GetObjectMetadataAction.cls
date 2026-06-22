global with sharing class GetObjectMetadataAction {

    global class Request {
        @InvocableVariable(label='Object Name' required=true)
        global String objectName;

        @InvocableVariable(label='Include Fields')
        global Boolean includeFields;

        @InvocableVariable(label='Include Relationships')
        global Boolean includeRelationships;

        @InvocableVariable(label='Field Types Filter (comma-separated)')
        global String fieldTypesFilter;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Object Metadata'
        description='Get fields, relationships, and describe info for any Salesforce object'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Boolean incFields = req.includeFields != false;
                Boolean incRels   = req.includeRelationships != false;

                Schema.SObjectType objType = Schema.getGlobalDescribe().get(req.objectName);
                if (objType == null) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'Object not found: ' + req.objectName
                    });
                    responses.add(res);
                    continue;
                }

                Schema.DescribeSObjectResult describe = objType.getDescribe();
                Map<String, Object> response = new Map<String, Object>{
                    'success'     => true,
                    'objectName'  => req.objectName,
                    'label'       => describe.getLabel(),
                    'pluralLabel' => describe.getLabelPlural(),
                    'keyPrefix'   => describe.getKeyPrefix(),
                    'isCustom'    => describe.isCustom(),
                    'isQueryable' => describe.isQueryable()
                };

                Set<String> typeFilter = new Set<String>();
                if (String.isNotBlank(req.fieldTypesFilter)) {
                    for (String t : req.fieldTypesFilter.split(',')) {
                        typeFilter.add(t.trim().toLowerCase());
                    }
                }

                if (incFields) {
                    List<Map<String, Object>> fields = new List<Map<String, Object>>();
                    for (Schema.SObjectField f : describe.fields.getMap().values()) {
                        Schema.DescribeFieldResult fd = f.getDescribe();
                        String ftype = fd.getType().name().toLowerCase();
                        if (!typeFilter.isEmpty() && !typeFilter.contains(ftype)) continue;
                        fields.add(new Map<String, Object>{
                            'name'     => fd.getName(),
                            'label'    => fd.getLabel(),
                            'type'     => ftype,
                            'length'   => fd.getLength(),
                            'required' => !fd.isNillable(),
                            'unique'   => fd.isUnique(),
                            'custom'   => fd.isCustom()
                        });
                    }
                    response.put('fields', fields);
                    response.put('field_count', fields.size());
                }

                if (incRels) {
                    List<Map<String, Object>> rels = new List<Map<String, Object>>();
                    for (Schema.ChildRelationship cr : describe.getChildRelationships()) {
                        rels.add(new Map<String, Object>{
                            'childObject'      => String.valueOf(cr.getChildSObject()),
                            'field'            => String.valueOf(cr.getField()),
                            'relationshipName' => cr.getRelationshipName()
                        });
                    }
                    response.put('relationships', rels);
                    response.put('relationship_count', rels.size());
                }

                res.result = JSON.serialize(response);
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
