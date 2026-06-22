global with sharing class GetBulkJobStatusAction {

    global class Request {
        @InvocableVariable(label='Job ID' required=true)
        global String jobId;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Bulk Job Status'
        description='Get the status of a Bulk API 2.0 job by its job ID'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                List<AsyncApexJob> jobs = [
                    SELECT Id, Status, JobType, TotalJobItems, JobItemsProcessed,
                           NumberOfErrors, CreatedDate, CompletedDate,
                           ExtendedStatus, ApexClass.Name
                    FROM AsyncApexJob WHERE Id = :req.jobId LIMIT 1
                ];
                if (jobs.isEmpty()) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'Job not found: ' + req.jobId
                    });
                } else {
                    AsyncApexJob job = jobs[0];
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success'           => true,
                        'job_id'            => req.jobId,
                        'state'             => job.Status,
                        'job_type'          => job.JobType,
                        'records_processed' => job.JobItemsProcessed,
                        'records_failed'    => job.NumberOfErrors,
                        'total_items'       => job.TotalJobItems,
                        'created_date'      => String.valueOf(job.CreatedDate),
                        'completed_date'    => String.valueOf(job.CompletedDate),
                        'extended_status'   => job.ExtendedStatus,
                        'apex_class'        => job.ApexClass?.Name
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
