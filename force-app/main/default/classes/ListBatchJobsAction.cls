global with sharing class ListBatchJobsAction {

    global class Request {
        @InvocableVariable(label='Status Filter')
        global String status;

        @InvocableVariable(label='Max Results')
        global Integer maxResults;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='List Batch Jobs'
        description='List Batch Apex jobs with optional status filter (all, queued, processing, completed, failed, aborted)'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Integer maxRec = (req.maxResults != null) ? req.maxResults : 100;
                String statusFilter = String.isBlank(req.status) ? 'all' : req.status.toLowerCase();

                String q = 'SELECT Id, JobType, Status, TotalJobItems, JobItemsProcessed, ' +
                           'NumberOfErrors, CreatedDate, CompletedDate, ' +
                           'CreatedBy.Name, ApexClass.Name FROM AsyncApexJob';

                if (statusFilter != 'all') {
                    String s = statusFilter.substring(0,1).toUpperCase() + statusFilter.substring(1);
                    q += ' WHERE Status = \'' + String.escapeSingleQuotes(s) + '\'';
                }
                q += ' ORDER BY CreatedDate DESC LIMIT ' + maxRec;

                List<AsyncApexJob> jobs = Database.query(q);
                res.result = JSON.serialize(new Map<String, Object>{
                    'success'      => true,
                    'total_count'  => jobs.size(),
                    'status_filter'=> statusFilter,
                    'jobs'         => jobs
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
