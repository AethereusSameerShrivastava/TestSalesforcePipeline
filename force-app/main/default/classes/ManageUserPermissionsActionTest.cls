@isTest
private class ManageUserPermissionsActionTest {

    @isTest
    static void testGetPermissionsForCurrentUser() {
        ManageUserPermissionsAction.Request req = new ManageUserPermissionsAction.Request();
        req.action   = 'list';
        req.username = UserInfo.getUserName();

        Test.startTest();
        List<ManageUserPermissionsAction.Response> responses = ManageUserPermissionsAction.runAction(
            new List<ManageUserPermissionsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('profile'));
        System.assertNotEquals(null, result.get('permissionSets'));
    }

    @isTest
    static void testListPermissionSets() {
        ManageUserPermissionsAction.Request req = new ManageUserPermissionsAction.Request();
        req.action = 'list_permission_sets';

        Test.startTest();
        List<ManageUserPermissionsAction.Response> responses = ManageUserPermissionsAction.runAction(
            new List<ManageUserPermissionsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('permissionSets'));
    }

    @isTest
    static void testInvalidAction() {
        ManageUserPermissionsAction.Request req = new ManageUserPermissionsAction.Request();
        req.action = 'invalid_action_xyz';

        Test.startTest();
        List<ManageUserPermissionsAction.Response> responses = ManageUserPermissionsAction.runAction(
            new List<ManageUserPermissionsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
