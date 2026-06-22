global with sharing class AnalyzeObjectDependenciesAction {

    global class Request {
        @InvocableVariable(label='Object Name' required=true)
        global String objectName;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Analyze Object Dependencies'
        description='Analyze lookup/master-detail relationships and dependencies for a Salesforce object'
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

                Schema.DescribeSObjectResult d = objType.getDescribe();

                // Outgoing references (lookup/master-detail FROM this object)
                List<Map<String, Object>> outgoing = new List<Map<String, Object>>();
                for (Schema.SObjectField f : d.fields.getMap().values()) {
                    Schema.DescribeFieldResult fd = f.getDescribe();
                    Schema.DisplayType ft = fd.getType();
                    if (ft == Schema.DisplayType.REFERENCE) {
                        for (Schema.SObjectType ref : fd.getReferenceTo()) {
                            outgoing.add(new Map<String, Object>{
                                'field'        => fd.getName(),
                                'referenceTo'  => String.valueOf(ref),
                                'type'         => ft.name()
                            });
                        }
                    }
                }

                // Incoming references (child objects pointing TO this object)
                List<Map<String, Object>> incoming = new List<Map<String, Object>>();
                for (Schema.ChildRelationship cr : d.getChildRelationships()) {
                    if (String.isNotBlank(cr.getRelationshipName())) {
                        incoming.add(new Map<String, Object>{
                            'childObject'      => String.valueOf(cr.getChildSObject()),
                            'field'            => String.valueOf(cr.getField()),
                            'relationshipName' => cr.getRelationshipName()
                        });
                    }
                }

                // Triggers
                List<ApexTrigger> triggers = [
                    SELECT Id, Name, Status
                    FROM ApexTrigger
                    WHERE TableEnumOrId = :req.objectName
                ];

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'              => true,
                    'objectName'           => req.objectName,
                    'outgoing_references'  => outgoing,
                    'incoming_references'  => incoming,
                    'triggers'             => triggers,
                    'outgoing_count'       => outgoing.size(),
                    'incoming_count'       => incoming.size()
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
