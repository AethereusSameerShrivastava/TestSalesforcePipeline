global with sharing class GetDebugLogsAction {

    global class Request {
        @InvocableVariable(label='Username Filter')
        global String userName;

        @InvocableVariable(label='Max Logs')
        global Integer maxLogs;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Debug Logs'
        description='Retrieve recent Apex debug logs, optionally filtered by username'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Integer lim = (req.maxLogs != null && req.maxLogs > 0) ? req.maxLogs : 10;
                String q = 'SELECT Id, Application, DurationMilliseconds, Location, ' +
                           'LogLength, LogUser.Name, Operation, Request, StartTime, Status ' +
                           'FROM ApexLog';
                if (String.isNotBlank(req.userName)) {
                    q += ' WHERE LogUser.Name = \'' + String.escapeSingleQuotes(req.userName) + '\'';
                }
                q += ' ORDER BY StartTime DESC LIMIT ' + lim;

                List<ApexLog> logs = Database.query(q);
                res.result = JSON.serialize(new Map<String, Object>{
                    'success'     => true,
                    'total_count' => logs.size(),
                    'logs'        => logs,
                    'message'     => 'Use log ID with GetDebugLogBodyAction to fetch full content'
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
