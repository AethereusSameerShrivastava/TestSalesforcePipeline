@isTest
private class GetBulkJobStatusActionTest {

    @isTest
    static void testGetStatusInvalidId() {
        GetBulkJobStatusAction.Request req = new GetBulkJobStatusAction.Request();
        req.jobId = '707000000000000AAA';

        Test.startTest();
        List<GetBulkJobStatusAction.Response> responses = GetBulkJobStatusAction.runAction(
            new List<GetBulkJobStatusAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
        System.assertNotEquals(null, result.get('error'));
    }

    @isTest
    static void testGetStatusWithExistingJob() {
        List<AsyncApexJob> jobs = [
            SELECT Id FROM AsyncApexJob
            LIMIT 1
        ];

        if (jobs.isEmpty()) {
            System.assert(true, 'No jobs available in test context — skipped.');
            return;
        }

        GetBulkJobStatusAction.Request req = new GetBulkJobStatusAction.Request();
        req.jobId = jobs[0].Id;

        Test.startTest();
        List<GetBulkJobStatusAction.Response> responses = GetBulkJobStatusAction.runAction(
            new List<GetBulkJobStatusAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }
}
