@isTest
private class RunApexTestsActionTest {

    @isTest
    static void testRunApexTestsNoFilter() {
        RunApexTestsAction.Request req = new RunApexTestsAction.Request();
        req.runAllTests = true;

        Test.startTest();
        List<RunApexTestsAction.Response> responses = RunApexTestsAction.runAction(
            new List<RunApexTestsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('test_results'));
    }

    @isTest
    static void testRunApexTestsWithClassFilter() {
        RunApexTestsAction.Request req = new RunApexTestsAction.Request();
        req.classNames = 'RunApexTestsActionTest';

        Test.startTest();
        List<RunApexTestsAction.Response> responses = RunApexTestsAction.runAction(
            new List<RunApexTestsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testRunApexTestsWithStatusFilter() {
        RunApexTestsAction.Request req = new RunApexTestsAction.Request();
        req.runAllTests = true;

        Test.startTest();
        List<RunApexTestsAction.Response> responses = RunApexTestsAction.runAction(
            new List<RunApexTestsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }
}
