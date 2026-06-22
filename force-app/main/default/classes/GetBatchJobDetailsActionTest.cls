@isTest
private class GetBatchJobDetailsActionTest {

    @isTest
    static void testJobNotFound() {
        GetBatchJobDetailsAction.Request req = new GetBatchJobDetailsAction.Request();
        req.jobId = '707000000000000AAA';

        Test.startTest();
        List<GetBatchJobDetailsAction.Response> responses = GetBatchJobDetailsAction.runAction(
            new List<GetBatchJobDetailsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
        System.assertNotEquals(null, result.get('error'));
    }

    @isTest
    static void testWithExistingJob() {
        // Query an existing completed job if available
        List<AsyncApexJob> jobs = [
            SELECT Id FROM AsyncApexJob
            WHERE Status = 'Completed' LIMIT 1
        ];

        if (jobs.isEmpty()) {
            // No completed jobs — just verify error handling
            GetBatchJobDetailsAction.Request req = new GetBatchJobDetailsAction.Request();
            req.jobId = '707000000000001AAA';
            List<GetBatchJobDetailsAction.Response> responses = GetBatchJobDetailsAction.runAction(
                new List<GetBatchJobDetailsAction.Request>{ req }
            );
            Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
            System.assertEquals(false, result.get('success'));
        } else {
            GetBatchJobDetailsAction.Request req = new GetBatchJobDetailsAction.Request();
            req.jobId = jobs[0].Id;

            Test.startTest();
            List<GetBatchJobDetailsAction.Response> responses = GetBatchJobDetailsAction.runAction(
                new List<GetBatchJobDetailsAction.Request>{ req }
            );
            Test.stopTest();

            Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
            System.assertEquals(true, result.get('success'));
        }
    }
}
