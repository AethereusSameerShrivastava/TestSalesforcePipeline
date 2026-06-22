@isTest
private class GetCurrentUserInfoActionTest {

    @isTest
    static void testGetCurrentUserInfo() {
        GetCurrentUserInfoAction.Request req = new GetCurrentUserInfoAction.Request();

        Test.startTest();
        List<GetCurrentUserInfoAction.Response> responses = GetCurrentUserInfoAction.runAction(
            new List<GetCurrentUserInfoAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertEquals(UserInfo.getUserId(), result.get('userId'));
        System.assertNotEquals(null, result.get('user'));
        System.assertNotEquals(null, result.get('timestamp'));
    }

    @isTest
    static void testOrgIdPresent() {
        GetCurrentUserInfoAction.Request req = new GetCurrentUserInfoAction.Request();

        Test.startTest();
        List<GetCurrentUserInfoAction.Response> responses = GetCurrentUserInfoAction.runAction(
            new List<GetCurrentUserInfoAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(UserInfo.getOrganizationId(), result.get('orgId'));
    }
}
