@isTest
private class ExecuteAnonymousApexActionTest {

    @isTest
    static void testExecuteSoqlStatement() {
        ExecuteAnonymousApexAction.Request req = new ExecuteAnonymousApexAction.Request();
        req.apexCode = 'SELECT Id, Name FROM Account LIMIT 1';

        Test.startTest();
        List<ExecuteAnonymousApexAction.Response> responses = ExecuteAnonymousApexAction.runAction(
            new List<ExecuteAnonymousApexAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('records'));
    }

    @isTest
    static void testExecuteInvalidCode() {
        ExecuteAnonymousApexAction.Request req = new ExecuteAnonymousApexAction.Request();
        req.apexCode = 'THIS IS NOT VALID';

        Test.startTest();
        List<ExecuteAnonymousApexAction.Response> responses = ExecuteAnonymousApexAction.runAction(
            new List<ExecuteAnonymousApexAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertNotEquals(null, result.get('success'));
        System.assertNotEquals(null, result.get('guidance'));
    }

    @isTest
    static void testEmptyCode() {
        ExecuteAnonymousApexAction.Request req = new ExecuteAnonymousApexAction.Request();
        req.apexCode = '';

        Test.startTest();
        List<ExecuteAnonymousApexAction.Response> responses = ExecuteAnonymousApexAction.runAction(
            new List<ExecuteAnonymousApexAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
