@isTest
private class ListScheduledJobsActionTest {

    @isTest
    static void testListScheduledJobs() {
        ListScheduledJobsAction.Request req = new ListScheduledJobsAction.Request();

        Test.startTest();
        List<ListScheduledJobsAction.Response> responses = ListScheduledJobsAction.runAction(
            new List<ListScheduledJobsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('scheduled_jobs'));
        System.assertNotEquals(null, result.get('total_count'));
    }
}
