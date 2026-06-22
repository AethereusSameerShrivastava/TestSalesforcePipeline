global with sharing class GetBatchJobDetailsAction {

    global class Request {
        @InvocableVariable(label='Job ID' required=true)
        global String jobId;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Batch Job Details'
        description='Get detailed information about a specific Batch Apex job by ID'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                List<AsyncApexJob> jobs = [
                    SELECT Id, JobType, Status, TotalJobItems, JobItemsProcessed,
                           NumberOfErrors, CreatedDate, CompletedDate, MethodName,
                           ExtendedStatus, CreatedBy.Name, ApexClass.Name
                    FROM AsyncApexJob WHERE Id = :req.jobId
                ];
                if (jobs.isEmpty()) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'Job ' + req.jobId + ' not found'
                    });
                } else {
                    List<AsyncApexJob> batchItems = [
                        SELECT Id, Status, NumberOfErrors, TotalJobItems,
                               JobItemsProcessed, ExtendedStatus, CreatedDate, CompletedDate
                        FROM AsyncApexJob WHERE ParentJobId = :req.jobId
                    ];
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success'     => true,
                        'job'         => jobs[0],
                        'batch_items' => batchItems,
                        'batch_count' => batchItems.size()
                    });
                }
            } catch (Exception e) {
                res.result = JSON.serialize(new Map<String, Object>{
                    'success' => false, 'error' => e.getMessage()
                });
            }
            responses.add(res);
        }
        return responses;
    }
}
