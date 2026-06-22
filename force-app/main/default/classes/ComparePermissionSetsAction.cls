global with sharing class ComparePermissionSetsAction {

    global class Request {
        @InvocableVariable(label='Permission Set Name 1' required=true)
        global String permSetName1;

        @InvocableVariable(label='Permission Set Name 2' required=true)
        global String permSetName2;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Compare Permission Sets'
        description='Compare two Salesforce permission sets and show object/field permission differences'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                List<PermissionSet> ps = [
                    SELECT Id, Name, Label
                    FROM PermissionSet
                    WHERE Name IN (:req.permSetName1, :req.permSetName2)
                ];
                if (ps.size() < 2) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'One or both permission sets not found'
                    });
                    responses.add(res);
                    continue;
                }

                Id ps1Id = ps[0].Name == req.permSetName1 ? ps[0].Id : ps[1].Id;
                Id ps2Id = ps[0].Name == req.permSetName2 ? ps[0].Id : ps[1].Id;

                List<ObjectPermissions> ps1Obj = [
                    SELECT SObjectType, PermissionsRead, PermissionsCreate, PermissionsEdit, PermissionsDelete
                    FROM ObjectPermissions WHERE ParentId = :ps1Id
                ];
                List<ObjectPermissions> ps2Obj = [
                    SELECT SObjectType, PermissionsRead, PermissionsCreate, PermissionsEdit, PermissionsDelete
                    FROM ObjectPermissions WHERE ParentId = :ps2Id
                ];

                Map<String, ObjectPermissions> map1 = new Map<String, ObjectPermissions>();
                Map<String, ObjectPermissions> map2 = new Map<String, ObjectPermissions>();
                for (ObjectPermissions op : ps1Obj) map1.put(op.SObjectType, op);
                for (ObjectPermissions op : ps2Obj) map2.put(op.SObjectType, op);

                Set<String> allObjs = new Set<String>();
                allObjs.addAll(map1.keySet());
                allObjs.addAll(map2.keySet());

                List<Map<String, Object>> diffs = new List<Map<String, Object>>();
                for (String obj : allObjs) {
                    ObjectPermissions o1 = map1.get(obj);
                    ObjectPermissions o2 = map2.get(obj);
                    Boolean r1 = o1 != null ? o1.PermissionsRead   : false;
                    Boolean r2 = o2 != null ? o2.PermissionsRead   : false;
                    Boolean c1 = o1 != null ? o1.PermissionsCreate : false;
                    Boolean c2 = o2 != null ? o2.PermissionsCreate : false;
                    Boolean e1 = o1 != null ? o1.PermissionsEdit   : false;
                    Boolean e2 = o2 != null ? o2.PermissionsEdit   : false;
                    Boolean d1 = o1 != null ? o1.PermissionsDelete : false;
                    Boolean d2 = o2 != null ? o2.PermissionsDelete : false;

                    if (r1!=r2 || c1!=c2 || e1!=e2 || d1!=d2) {
                        diffs.add(new Map<String, Object>{
                            'object' => obj,
                            'permSet1' => new Map<String,Object>{'read'=>r1,'create'=>c1,'edit'=>e1,'delete'=>d1},
                            'permSet2' => new Map<String,Object>{'read'=>r2,'create'=>c2,'edit'=>e2,'delete'=>d2}
                        });
                    }
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'          => true,
                    'permSet1'         => req.permSetName1,
                    'permSet2'         => req.permSetName2,
                    'differences_count'=> diffs.size(),
                    'differences'      => diffs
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
