global with sharing class ExecuteAnonymousApexAction {

    global class Request {
        @InvocableVariable(label='Apex Code' required=true)
        global String apexCode;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Execute Anonymous Apex'
        description='Execute a SOQL query or simple Apex expression dynamically. Note: full anonymous Apex execution requires Tooling API callout.'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                // If the code looks like a SOQL query, execute it directly
                String code = req.apexCode.trim();
                if (code.toUpperCase().startsWith('SELECT')) {
                    List<SObject> records = Database.query(code);
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success'   => true,
                        'executed'  => code,
                        'type'      => 'SOQL',
                        'totalSize' => records.size(),
                        'records'   => records
                    });
                } else if (code.toUpperCase().startsWith('SELECT COUNT()')) {
                    Integer cnt = Database.countQuery(code);
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => true, 'type' => 'COUNT', 'count' => cnt
                    });
                } else {
                    // For true anonymous Apex, advise using Developer Console or Tooling API
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'message' => 'Full anonymous Apex execution requires Tooling API. ' +
                                     'For SOQL queries, pass a SELECT statement directly. ' +
                                     'For Apex code, use Developer Console > Execute Anonymous.',
                        'code'    => code,
                        'hint'    => 'If this is a SOQL query, ensure it starts with SELECT'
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
