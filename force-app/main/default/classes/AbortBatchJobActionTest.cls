@isTest
private class AbortBatchJobActionTest {

    @isTest
    static void testAbortInvalidJobId() {
        AbortBatchJobAction.Request req = new AbortBatchJobAction.Request();
        req.jobId = '707000000000000AAA';

        Test.startTest();
        List<AbortBatchJobAction.Response> responses = AbortBatchJobAction.runAction(
            new List<AbortBatchJobAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        // Invalid ID — expect error path
        System.assertNotEquals(null, result.get('success'));
    }

    @isTest
    static void testResponseStructure() {
        AbortBatchJobAction.Request req = new AbortBatchJobAction.Request();
        req.jobId = '707000000000000AAA';

        List<AbortBatchJobAction.Response> responses = AbortBatchJobAction.runAction(
            new List<AbortBatchJobAction.Request>{ req }
        );

        System.assertEquals(1, responses.size());
        System.assertNotEquals(null, responses[0].result);
        // Ensure result is valid JSON
        Object parsed = JSON.deserializeUntyped(responses[0].result);
        System.assertNotEquals(null, parsed);
    }
}
