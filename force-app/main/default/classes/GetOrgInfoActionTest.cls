@isTest
private class GetOrgInfoActionTest {

    @isTest
    static void testGetOrgInfo() {
        GetOrgInfoAction.Request req = new GetOrgInfoAction.Request();

        Test.startTest();
        List<GetOrgInfoAction.Response> responses = GetOrgInfoAction.runAction(
            new List<GetOrgInfoAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('org'));
    }

    @isTest
    static void testMultipleRequests() {
        List<GetOrgInfoAction.Request> requests = new List<GetOrgInfoAction.Request>{
            new GetOrgInfoAction.Request(),
            new GetOrgInfoAction.Request()
        };

        Test.startTest();
        List<GetOrgInfoAction.Response> responses = GetOrgInfoAction.runAction(requests);
        Test.stopTest();

        System.assertEquals(2, responses.size());
        for (GetOrgInfoAction.Response r : responses) {
            Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(r.result);
            System.assertEquals(true, result.get('success'));
        }
    }
}
