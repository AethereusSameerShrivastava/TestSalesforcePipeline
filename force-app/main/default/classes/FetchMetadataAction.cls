global with sharing class FetchMetadataAction {

    global class Request {
        @InvocableVariable(label='Metadata Type (ApexClass/ApexTrigger/Flow/PermissionSet/StaticResource/CustomField)' required=true)
        global String metadataType;

        @InvocableVariable(label='Name (e.g. AccountService or Account.MyField__c)' required=true)
        global String name;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Fetch Metadata'
        description='Fetch a specific metadata item by type and name (ApexClass, ApexTrigger, Flow, PermissionSet, etc.)'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String type = req.metadataType.toLowerCase().trim();

                if (type == 'apexclass' || type == 'apex' || type == 'class') {
                    List<ApexClass> items = [
                        SELECT Id, Name, ApiVersion, Status, Body,
                               LengthWithoutComments, CreatedDate, LastModifiedDate
                        FROM ApexClass WHERE Name = :req.name LIMIT 1
                    ];
                    res.result = items.isEmpty()
                        ? JSON.serialize(new Map<String, Object>{'success'=>false,'error'=>'Not found: '+req.name})
                        : JSON.serialize(new Map<String, Object>{'success'=>true,'record'=>items[0]});

                } else if (type == 'apextrigger' || type == 'trigger') {
                    List<ApexTrigger> items = [
                        SELECT Id, Name, TableEnumOrId, Status, Body, ApiVersion
                        FROM ApexTrigger WHERE Name = :req.name LIMIT 1
                    ];
                    res.result = items.isEmpty()
                        ? JSON.serialize(new Map<String, Object>{'success'=>false,'error'=>'Not found: '+req.name})
                        : JSON.serialize(new Map<String, Object>{'success'=>true,'record'=>items[0]});

                } else if (type == 'flow') {
                    List<FlowDefinitionView> items = [
                        SELECT Id, ApiName, Label, ProcessType, IsActive, Description
                        FROM FlowDefinitionView WHERE ApiName = :req.name LIMIT 1
                    ];
                    res.result = items.isEmpty()
                        ? JSON.serialize(new Map<String, Object>{'success'=>false,'error'=>'Not found: '+req.name})
                        : JSON.serialize(new Map<String, Object>{'success'=>true,'record'=>items[0]});

                } else if (type == 'permissionset' || type == 'permset') {
                    List<PermissionSet> items = [
                        SELECT Id, Name, Label, Description, IsOwnedByProfile
                        FROM PermissionSet WHERE Name = :req.name LIMIT 1
                    ];
                    res.result = items.isEmpty()
                        ? JSON.serialize(new Map<String, Object>{'success'=>false,'error'=>'Not found: '+req.name})
                        : JSON.serialize(new Map<String, Object>{'success'=>true,'record'=>items[0]});

                } else if (type == 'staticresource' || type == 'static') {
                    List<StaticResource> items = [
                        SELECT Id, Name, ContentType, BodyLength, Description, CacheControl
                        FROM StaticResource WHERE Name = :req.name LIMIT 1
                    ];
                    res.result = items.isEmpty()
                        ? JSON.serialize(new Map<String, Object>{'success'=>false,'error'=>'Not found: '+req.name})
                        : JSON.serialize(new Map<String, Object>{'success'=>true,'record'=>items[0]});

                } else if (type == 'customfield' || type == 'field') {
                    // name format: ObjectName.FieldApiName
                    List<String> parts = req.name.split('\\.');
                    if (parts.size() < 2) {
                        res.result = JSON.serialize(new Map<String, Object>{
                            'success' => false,
                            'error'   => 'CustomField name must be in format ObjectName.FieldName__c'
                        });
                    } else {
                        String objName   = parts[0];
                        String fieldName = parts[1];
                        Schema.SObjectType objType = Schema.getGlobalDescribe().get(objName);
                        if (objType == null) {
                            res.result = JSON.serialize(new Map<String, Object>{
                                'success' => false, 'error' => 'Object not found: ' + objName
                            });
                        } else {
                            Schema.SObjectField field = objType.getDescribe().fields.getMap().get(fieldName);
                            if (field == null) {
                                res.result = JSON.serialize(new Map<String, Object>{
                                    'success' => false, 'error' => 'Field not found: ' + req.name
                                });
                            } else {
                                Schema.DescribeFieldResult fd = field.getDescribe();
                                res.result = JSON.serialize(new Map<String, Object>{
                                    'success' => true,
                                    'field' => new Map<String, Object>{
                                        'name'       => fd.getName(),
                                        'label'      => fd.getLabel(),
                                        'type'       => fd.getType().name(),
                                        'length'     => fd.getLength(),
                                        'required'   => !fd.isNillable(),
                                        'unique'     => fd.isUnique(),
                                        'custom'     => fd.isCustom(),
                                        'accessible' => fd.isAccessible(),
                                        'updateable' => fd.isUpdateable()
                                    }
                                });
                            }
                        }
                    }
                } else {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'Unsupported type: ' + req.metadataType
                    });
                }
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
