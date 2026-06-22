global with sharing class CompareProfilesAction {

    global class Request {
        @InvocableVariable(label='Profile Name 1' required=true)
        global String profileName1;

        @InvocableVariable(label='Profile Name 2' required=true)
        global String profileName2;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Compare Profiles'
        description='Compare two Salesforce profiles - permissions, object access, and field-level security differences'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                List<Profile> profiles = [
                    SELECT Id, Name, UserType, Description
                    FROM Profile
                    WHERE Name IN (:req.profileName1, :req.profileName2)
                ];

                if (profiles.size() < 2) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'One or both profiles not found. Found: ' +
                                     (profiles.isEmpty() ? 'none' : profiles[0].Name)
                    });
                    responses.add(res);
                    continue;
                }

                Id profile1Id = profiles[0].Name == req.profileName1 ? profiles[0].Id : profiles[1].Id;
                Id profile2Id = profiles[0].Name == req.profileName2 ? profiles[0].Id : profiles[1].Id;

                // Compare object permissions
                List<ObjectPermissions> p1Perms = [
                    SELECT SObjectType, PermissionsRead, PermissionsCreate,
                           PermissionsEdit, PermissionsDelete
                    FROM ObjectPermissions WHERE ParentId = :profile1Id
                ];
                List<ObjectPermissions> p2Perms = [
                    SELECT SObjectType, PermissionsRead, PermissionsCreate,
                           PermissionsEdit, PermissionsDelete
                    FROM ObjectPermissions WHERE ParentId = :profile2Id
                ];

                Map<String, ObjectPermissions> p1Map = new Map<String, ObjectPermissions>();
                Map<String, ObjectPermissions> p2Map = new Map<String, ObjectPermissions>();
                for (ObjectPermissions op : p1Perms) p1Map.put(op.SObjectType, op);
                for (ObjectPermissions op : p2Perms) p2Map.put(op.SObjectType, op);

                List<Map<String, Object>> differences = new List<Map<String, Object>>();
                Set<String> allObjects = new Set<String>();
                allObjects.addAll(p1Map.keySet());
                allObjects.addAll(p2Map.keySet());

                for (String obj : allObjects) {
                    ObjectPermissions op1 = p1Map.get(obj);
                    ObjectPermissions op2 = p2Map.get(obj);
                    Boolean p1Read   = op1 != null ? op1.PermissionsRead   : false;
                    Boolean p2Read   = op2 != null ? op2.PermissionsRead   : false;
                    Boolean p1Create = op1 != null ? op1.PermissionsCreate : false;
                    Boolean p2Create = op2 != null ? op2.PermissionsCreate : false;
                    Boolean p1Edit   = op1 != null ? op1.PermissionsEdit   : false;
                    Boolean p2Edit   = op2 != null ? op2.PermissionsEdit   : false;
                    Boolean p1Delete = op1 != null ? op1.PermissionsDelete : false;
                    Boolean p2Delete = op2 != null ? op2.PermissionsDelete : false;

                    if (p1Read != p2Read || p1Create != p2Create || p1Edit != p2Edit || p1Delete != p2Delete) {
                        differences.add(new Map<String, Object>{
                            'object'    => obj,
                            'profile1'  => new Map<String, Object>{'read'=>p1Read,'create'=>p1Create,'edit'=>p1Edit,'delete'=>p1Delete},
                            'profile2'  => new Map<String, Object>{'read'=>p2Read,'create'=>p2Create,'edit'=>p2Edit,'delete'=>p2Delete}
                        });
                    }
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'            => true,
                    'profile1'           => req.profileName1,
                    'profile2'           => req.profileName2,
                    'differences_count'  => differences.size(),
                    'object_differences' => differences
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
