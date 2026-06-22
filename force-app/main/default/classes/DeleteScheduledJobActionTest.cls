@isTest
private class DeleteScheduledJobActionTest {

    @isTest
    static void testDeleteInvalidJobId() {
        DeleteScheduledJobAction.Request req = new DeleteScheduledJobAction.Request();
        req.jobId = '08e000000000000AAA';

        Test.startTest();
        List<DeleteScheduledJobAction.Response> responses = DeleteScheduledJobAction.runAction(
            new List<DeleteScheduledJobAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertNotEquals(null, result.get('success'));
    }

    @isTest
    static void testResultIsValidJson() {
        DeleteScheduledJobAction.Request req = new DeleteScheduledJobAction.Request();
        req.jobId = '08e000000000001AAA';

        List<DeleteScheduledJobAction.Response> responses = DeleteScheduledJobAction.runAction(
            new List<DeleteScheduledJobAction.Request>{ req }
        );

        System.assertNotEquals(null, responses[0].result);
        Object parsed = JSON.deserializeUntyped(responses[0].result);
        System.assertNotEquals(null, parsed);
    }
}
