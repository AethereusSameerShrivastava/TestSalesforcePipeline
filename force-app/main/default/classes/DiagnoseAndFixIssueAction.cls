global with sharing class DiagnoseAndFixIssueAction {

    global class Request {
        @InvocableVariable(label='Issue Type (trigger/flow/validation/field/permission)' required=true)
        global String issueType;

        @InvocableVariable(label='Description' required=true)
        global String description;

        @InvocableVariable(label='Object Name')
        global String objectName;

        @InvocableVariable(label='Component Name')
        global String componentName;

        @InvocableVariable(label='Auto Fix')
        global Boolean autoFix;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Diagnose And Fix Issue'
        description='Diagnose Salesforce issues (trigger, flow, validation, field, permission) and suggest fixes'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String type = req.issueType.toLowerCase().trim();
                Map<String, Object> diagnosis = new Map<String, Object>{
                    'issue_type'   => type,
                    'description'  => req.description,
                    'object_name'  => req.objectName,
                    'component'    => req.componentName
                };

                if (type == 'trigger') {
                    List<ApexTrigger> triggers = String.isNotBlank(req.objectName) ?
                        [SELECT Id, Name, Status, Body FROM ApexTrigger WHERE TableEnumOrId = :req.objectName] :
                        [SELECT Id, Name, Status, Body FROM ApexTrigger WHERE Name = :req.componentName LIMIT 1];
                    diagnosis.put('triggers_found', triggers);
                    diagnosis.put('suggestions', new List<String>{
                        'Check trigger order and execution context',
                        'Verify governor limits are not exceeded',
                        'Check for recursive trigger execution',
                        'Review before/after context usage'
                    });

                } else if (type == 'flow') {
                    List<FlowDefinitionView> flows = String.isNotBlank(req.componentName) ?
                        [SELECT Id, ApiName, Label, IsActive, ProcessType FROM FlowDefinitionView WHERE ApiName = :req.componentName LIMIT 1] :
                        [SELECT Id, ApiName, Label, IsActive, ProcessType FROM FlowDefinitionView WHERE Label LIKE :('%' + req.description + '%') LIMIT 5];
                    diagnosis.put('flows_found', flows);
                    diagnosis.put('suggestions', new List<String>{
                        'Check flow version activation status',
                        'Verify required fields are populated',
                        'Check fault paths are handled',
                        'Review interview variables and formula fields'
                    });

                } else if (type == 'validation') {
                    diagnosis.put('suggestions', new List<String>{
                        'Review the error condition formula logic',
                        'Check ISCHANGED/ISNEW usage in formula',
                        'Verify the profile/record type conditions',
                        'Test formula in Developer Console'
                    });

                } else if (type == 'field') {
                    if (String.isNotBlank(req.objectName) && String.isNotBlank(req.componentName)) {
                        Schema.SObjectType objType = Schema.getGlobalDescribe().get(req.objectName);
                        if (objType != null) {
                            Schema.DescribeFieldResult fd = objType.getDescribe().fields.getMap()
                                .get(req.componentName)?.getDescribe();
                            if (fd != null) {
                                diagnosis.put('field_info', new Map<String, Object>{
                                    'name'       => fd.getName(),
                                    'type'       => fd.getType().name(),
                                    'accessible' => fd.isAccessible(),
                                    'updateable' => fd.isUpdateable(),
                                    'required'   => !fd.isNillable()
                                });
                            }
                        }
                    }
                    diagnosis.put('suggestions', new List<String>{
                        'Check field-level security for the current profile',
                        'Verify the field is on the page layout',
                        'Check if field is required but not populated',
                        'Review field dependencies'
                    });

                } else if (type == 'permission') {
                    diagnosis.put('suggestions', new List<String>{
                        'Check profile object CRUD permissions',
                        'Verify field-level security settings',
                        'Review assigned permission sets',
                        'Check sharing rules and OWD settings'
                    });
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'   => true,
                    'diagnosis' => diagnosis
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
