global with sharing class ListScheduledJobsAction {

    global class Request {
        @InvocableVariable(label='Placeholder')
        global String placeholder;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='List Scheduled Jobs'
        description='List all scheduled Apex jobs with their next fire time and cron expression'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                List<CronTrigger> jobs = [
                    SELECT Id, CronJobDetail.Name, CronJobDetail.JobType, State,
                           CronExpression, PreviousFireTime, NextFireTime,
                           StartTime, EndTime, CreatedBy.Name, CreatedDate
                    FROM CronTrigger
                    WHERE CronJobDetail.JobType IN ('ScheduledApex', '7')
                    ORDER BY NextFireTime
                ];
                res.result = JSON.serialize(new Map<String, Object>{
                    'success'        => true,
                    'total_count'    => jobs.size(),
                    'scheduled_jobs' => jobs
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
