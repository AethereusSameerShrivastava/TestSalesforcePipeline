global with sharing class AbortBatchJobAction {

    global class Request {
        @InvocableVariable(label='Job ID' required=true)
        global String jobId;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Abort Batch Job'
        description='Abort a running or queued Batch Apex job by ID'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                System.abortJob(req.jobId);
                res.result = JSON.serialize(new Map<String, Object>{
                    'success' => true,
                    'job_id'  => req.jobId,
                    'message' => 'Job aborted successfully'
                });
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
