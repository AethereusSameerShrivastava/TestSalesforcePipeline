global with sharing class AssignPermissionSetAction {

    global class Request {
        @InvocableVariable(label='Username' required=true)
        global String username;

        @InvocableVariable(label='Permission Set Name' required=true)
        global String permissionSetName;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Assign Permission Set'
        description='Assign a permission set to a user by username and permission set API name'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                List<User> users = [SELECT Id FROM User WHERE Username = :req.username LIMIT 1];
                if (users.isEmpty()) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false, 'error' => 'User not found: ' + req.username
                    });
                    responses.add(res);
                    continue;
                }

                List<PermissionSet> psets = [
                    SELECT Id, Label FROM PermissionSet WHERE Name = :req.permissionSetName LIMIT 1
                ];
                if (psets.isEmpty()) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false, 'error' => 'Permission set not found: ' + req.permissionSetName
                    });
                    responses.add(res);
                    continue;
                }

                List<PermissionSetAssignment> existing = [
                    SELECT Id FROM PermissionSetAssignment
                    WHERE AssigneeId = :users[0].Id AND PermissionSetId = :psets[0].Id
                ];
                if (!existing.isEmpty()) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => '"' + req.permissionSetName + '" is already assigned to ' + req.username
                    });
                    responses.add(res);
                    continue;
                }

                insert new PermissionSetAssignment(
                    AssigneeId      = users[0].Id,
                    PermissionSetId = psets[0].Id
                );

                res.result = JSON.serialize(new Map<String, Object>{
                    'success' => true,
                    'message' => 'Permission set "' + psets[0].Label + '" (' + req.permissionSetName +
                                 ') assigned to ' + req.username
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
