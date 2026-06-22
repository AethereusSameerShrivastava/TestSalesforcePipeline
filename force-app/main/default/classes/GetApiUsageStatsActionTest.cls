@isTest
private class GetApiUsageStatsActionTest {

    @isTest
    static void testGetApiUsageStats() {
        GetApiUsageStatsAction.Request req = new GetApiUsageStatsAction.Request();

        Test.startTest();
        List<GetApiUsageStatsAction.Response> responses = GetApiUsageStatsAction.runAction(
            new List<GetApiUsageStatsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('api_stats'));
    }

    @isTest
    static void testWithDaysParam() {
        GetApiUsageStatsAction.Request req = new GetApiUsageStatsAction.Request();
        req.days = 7;

        Test.startTest();
        List<GetApiUsageStatsAction.Response> responses = GetApiUsageStatsAction.runAction(
            new List<GetApiUsageStatsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }
}
