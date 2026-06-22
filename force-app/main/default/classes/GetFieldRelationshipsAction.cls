global with sharing class GetFieldRelationshipsAction {

    global class Request {
        @InvocableVariable(label='Object Name' required=true)
        global String objectName;

        @InvocableVariable(label='Include Lookup/Reference Fields (default: true)')
        global Boolean includeLookup;

        @InvocableVariable(label='Include Child Relationships (default: true)')
        global Boolean includeChildRelationships;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Field Relationships'
        description='Get all lookup/reference parent fields and child relationships for an object using Schema describe'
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

                Schema.DescribeSObjectResult describe = objType.getDescribe();
                Boolean inclLookup = (req.includeLookup          != false);
                Boolean inclChild  = (req.includeChildRelationships != false);

                List<Map<String, Object>> parentRels = new List<Map<String, Object>>();
                if (inclLookup) {
                    for (Schema.SObjectField f : describe.fields.getMap().values()) {
                        Schema.DescribeFieldResult fd = f.getDescribe();
                        if (fd.getType() != Schema.DisplayType.Reference) continue;

                        List<String> refs = new List<String>();
                        for (Schema.SObjectType refType : fd.getReferenceTo()) {
                            refs.add(String.valueOf(refType));
                        }
                        parentRels.add(new Map<String, Object>{
                            'fieldName'        => fd.getName(),
                            'fieldLabel'       => fd.getLabel(),
                            'referenceTo'      => refs,
                            'relationshipName' => fd.getRelationshipName(),
                            'required'         => !fd.isNillable(),
                            'custom'           => fd.isCustom()
                        });
                    }
                }

                List<Map<String, Object>> childRels = new List<Map<String, Object>>();
                if (inclChild) {
                    for (Schema.ChildRelationship cr : describe.getChildRelationships()) {
                        if (String.isBlank(cr.getRelationshipName())) continue;
                        childRels.add(new Map<String, Object>{
                            'childObject'      => String.valueOf(cr.getChildSObject()),
                            'field'            => String.valueOf(cr.getField()),
                            'relationshipName' => cr.getRelationshipName(),
                            'isCascadeDelete'  => cr.isCascadeDelete()
                        });
                    }
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'              => true,
                    'objectName'           => req.objectName,
                    'parent_relationships' => parentRels,
                    'parent_count'         => parentRels.size(),
                    'child_relationships'  => childRels,
                    'child_count'          => childRels.size()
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
