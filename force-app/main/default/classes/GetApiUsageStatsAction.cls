global with sharing class GetApiUsageStatsAction {

    global class Request {
        @InvocableVariable(label='Days Back')
        global Integer days;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get API Usage Stats'
        description='Get API usage statistics from EventLogFile for recent days (max 30)'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Integer d = (req.days != null && req.days > 0) ? Math.min(req.days, 30) : 7;
                DateTime startDt = System.now().addDays(-d);

                List<EventLogFile> logs = [
                    SELECT Id, LogDate, EventType, ApiVersion, LogFileLength
                    FROM EventLogFile
                    WHERE LogDate >= :startDt AND EventType = 'API'
                    ORDER BY LogDate DESC
                ];
                res.result = JSON.serialize(new Map<String, Object>{
                    'success'       => true,
                    'days'          => d,
                    'total_records' => logs.size(),
                    'usage_stats'   => logs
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
