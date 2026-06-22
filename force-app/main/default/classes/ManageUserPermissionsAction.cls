global with sharing class ManageUserPermissionsAction {

    global class Request {
        @InvocableVariable(label='Username' required=true)
        global String username;

        @InvocableVariable(label='Action (set_profile / assign_permset / remove_permset / list)' required=true)
        global String action;

        @InvocableVariable(label='Profile Name')
        global String profileName;

        @InvocableVariable(label='Permission Set Name')
        global String permissionSetName;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Manage User Permissions'
        description='Manage user profile, permission sets: set_profile, assign_permset, remove_permset, list'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String act = req.action.toLowerCase().trim();
                List<User> users = [
                    SELECT Id, Username, ProfileId, Profile.Name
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

                if (act == 'set_profile') {
                    List<Profile> profiles = [SELECT Id FROM Profile WHERE Name = :req.profileName LIMIT 1];
                    if (profiles.isEmpty()) {
                        res.result = JSON.serialize(new Map<String, Object>{
                            'success' => false,
                            'error'   => 'Profile not found: ' + req.profileName
                        });
                    } else {
                        u.ProfileId = profiles[0].Id;
                        update u;
                        res.result = JSON.serialize(new Map<String, Object>{
                            'success' => true,
                            'message' => 'Profile updated to ' + req.profileName + ' for ' + req.username
                        });
                    }

                } else if (act == 'assign_permset') {
                    List<PermissionSet> ps = [SELECT Id FROM PermissionSet WHERE Name = :req.permissionSetName LIMIT 1];
                    if (ps.isEmpty()) {
                        res.result = JSON.serialize(new Map<String, Object>{
                            'success' => false,
                            'error'   => 'Permission set not found: ' + req.permissionSetName
                        });
                    } else {
                        PermissionSetAssignment psa = new PermissionSetAssignment(
                            AssigneeId = u.Id, PermissionSetId = ps[0].Id
                        );
                        insert psa;
                        res.result = JSON.serialize(new Map<String, Object>{
                            'success' => true,
                            'message' => 'Permission set ' + req.permissionSetName + ' assigned to ' + req.username
                        });
                    }

                } else if (act == 'remove_permset') {
                    List<PermissionSet> ps = [SELECT Id FROM PermissionSet WHERE Name = :req.permissionSetName LIMIT 1];
                    if (!ps.isEmpty()) {
                        List<PermissionSetAssignment> assignments = [
                            SELECT Id FROM PermissionSetAssignment
                            WHERE AssigneeId = :u.Id AND PermissionSetId = :ps[0].Id
                        ];
                        if (!assignments.isEmpty()) {
                            delete assignments;
                            res.result = JSON.serialize(new Map<String, Object>{
                                'success' => true,
                                'message' => 'Permission set ' + req.permissionSetName + ' removed from ' + req.username
                            });
                        } else {
                            res.result = JSON.serialize(new Map<String, Object>{
                                'success' => false,
                                'error'   => 'Assignment not found for ' + req.permissionSetName
                            });
                        }
                    } else {
                        res.result = JSON.serialize(new Map<String, Object>{
                            'success' => false,
                            'error'   => 'Permission set not found: ' + req.permissionSetName
                        });
                    }

                } else if (act == 'list') {
                    List<PermissionSetAssignment> assignments = [
                        SELECT PermissionSet.Name, PermissionSet.Label, PermissionSet.IsOwnedByProfile
                        FROM PermissionSetAssignment WHERE AssigneeId = :u.Id
                    ];
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success'     => true,
                        'username'    => req.username,
                        'profile'     => u.Profile.Name,
                        'assignments' => assignments
                    });

                } else {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'Invalid action. Use: set_profile, assign_permset, remove_permset, list'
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
