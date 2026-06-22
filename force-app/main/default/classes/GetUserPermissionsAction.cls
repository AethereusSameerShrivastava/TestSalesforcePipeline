global with sharing class GetUserPermissionsAction {

    global class Request {
        @InvocableVariable(label='Username' required=true)
        global String username;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get User Permissions'
        description='Get all permission set assignments for a specific user by username'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                List<User> users = [
                    SELECT Id, Name, Username, Profile.Name, IsActive
                    FROM User WHERE Username = :req.username LIMIT 1
                ];
                if (users.isEmpty()) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'User not found: ' + req.username
                    });
                    responses.add(res);
                    continue;
                }
                User u = users[0];

                List<PermissionSetAssignment> assignments = [
                    SELECT PermissionSet.Id, PermissionSet.Name, PermissionSet.Label,
                           PermissionSet.Description, PermissionSet.IsOwnedByProfile, PermissionSet.Type
                    FROM PermissionSetAssignment
                    WHERE AssigneeId = :u.Id
                    ORDER BY PermissionSet.Label
                ];

                List<Map<String, Object>> permSets = new List<Map<String, Object>>();
                for (PermissionSetAssignment psa : assignments) {
                    if (!psa.PermissionSet.IsOwnedByProfile) {
                        permSets.add(new Map<String, Object>{
                            'id'          => psa.PermissionSet.Id,
                            'name'        => psa.PermissionSet.Name,
                            'label'       => psa.PermissionSet.Label,
                            'description' => psa.PermissionSet.Description,
                            'type'        => psa.PermissionSet.Type
                        });
                    }
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'           => true,
                    'userId'            => u.Id,
                    'username'          => u.Username,
                    'name'              => u.Name,
                    'profile'           => u.Profile.Name,
                    'isActive'          => u.IsActive,
                    'permission_sets'   => permSets,
                    'permset_count'     => permSets.size(),
                    'total_assignments' => assignments.size()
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
