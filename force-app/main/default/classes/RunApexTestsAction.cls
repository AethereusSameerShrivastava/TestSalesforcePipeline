global with sharing class RunApexTestsAction {

    global class Request {
        @InvocableVariable(label='Class Names (comma-separated)')
        global String classNames;

        @InvocableVariable(label='Run All Tests')
        global Boolean runAllTests;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Run Apex Tests'
        description='Get Apex test results. For running tests, use ApexTestQueueItem. Returns recent test results from ApexTestResult.'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String q = 'SELECT Id, ApexClass.Name, MethodName, Outcome, ' +
                           'RunTime, Message, StackTrace, SystemModstamp ' +
                           'FROM ApexTestResult';

                if (!Boolean.valueOf(req.runAllTests) && String.isNotBlank(req.classNames)) {
                    List<String> names = req.classNames.split(',');
                    List<String> escaped = new List<String>();
                    for (String n : names) {
                        escaped.add('\'' + String.escapeSingleQuotes(n.trim()) + '\'');
                    }
                    q += ' WHERE ApexClass.Name IN (' + String.join(escaped, ',') + ')';
                }
                q += ' ORDER BY SystemModstamp DESC LIMIT 200';

                List<ApexTestResult> results = Database.query(q);

                Integer passed = 0, failed = 0, skipped = 0;
                for (ApexTestResult r : results) {
                    if (r.Outcome == 'Pass') passed++;
                    else if (r.Outcome == 'Fail' || r.Outcome == 'CompileFail') failed++;
                    else skipped++;
                }
                res.result = JSON.serialize(new Map<String, Object>{
                    'success' => true,
                    'summary' => new Map<String, Object>{
                        'total' => results.size(), 'passed' => passed,
                        'failed' => failed, 'skipped' => skipped
                    },
                    'results' => results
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
