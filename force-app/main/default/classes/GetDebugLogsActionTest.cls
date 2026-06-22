@isTest
private class GetDebugLogsActionTest {

    @isTest
    static void testGetDebugLogsDefaultParams() {
        GetDebugLogsAction.Request req = new GetDebugLogsAction.Request();

        Test.startTest();
        List<GetDebugLogsAction.Response> responses = GetDebugLogsAction.runAction(
            new List<GetDebugLogsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('logs'));
    }

    @isTest
    static void testGetDebugLogsWithUserFilter() {
        GetDebugLogsAction.Request req = new GetDebugLogsAction.Request();
        req.userName = UserInfo.getUserName();
        req.maxLogs  = 5;

        Test.startTest();
        List<GetDebugLogsAction.Response> responses = GetDebugLogsAction.runAction(
            new List<GetDebugLogsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testGetDebugLogsWithTypeFilter() {
        GetDebugLogsAction.Request req = new GetDebugLogsAction.Request();
        req.userName = 'api';

        Test.startTest();
        List<GetDebugLogsAction.Response> responses = GetDebugLogsAction.runAction(
            new List<GetDebugLogsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }
}
