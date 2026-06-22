@isTest
private class ListBatchJobsActionTest {

    @isTest
    static void testListAllJobs() {
        ListBatchJobsAction.Request req = new ListBatchJobsAction.Request();
        req.status     = 'all';
        req.maxResults = 10;

        Test.startTest();
        List<ListBatchJobsAction.Response> responses = ListBatchJobsAction.runAction(
            new List<ListBatchJobsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('jobs'));
    }

    @isTest
    static void testListCompletedJobs() {
        ListBatchJobsAction.Request req = new ListBatchJobsAction.Request();
        req.status = 'completed';

        Test.startTest();
        List<ListBatchJobsAction.Response> responses = ListBatchJobsAction.runAction(
            new List<ListBatchJobsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertEquals('completed', result.get('status_filter'));
    }

    @isTest
    static void testDefaultParameters() {
        ListBatchJobsAction.Request req = new ListBatchJobsAction.Request();

        Test.startTest();
        List<ListBatchJobsAction.Response> responses = ListBatchJobsAction.runAction(
            new List<ListBatchJobsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }
}
