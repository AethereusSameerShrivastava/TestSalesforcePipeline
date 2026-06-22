global with sharing class SoqlQueryAction {

    global class Request {
        @InvocableVariable(label='SOQL Query' required=true)
        global String query;

        @InvocableVariable(label='Limit Records')
        global Integer recordLimit;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Execute SOQL Query'
        description='Execute a SOQL query and return results as JSON'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String q = req.query;
                if (req.recordLimit != null && !q.toUpperCase().contains('LIMIT')) {
                    q += ' LIMIT ' + req.recordLimit;
                }
                List<SObject> records = Database.query(q);
                Map<String, Object> result = new Map<String, Object>{
                    'success' => true,
                    'totalSize' => records.size(),
                    'records' => records
                };
                res.result = JSON.serialize(result);
            } catch (Exception e) {
                res.result = JSON.serialize(new Map<String, Object>{
                    'success' => false,
                    'error' => e.getMessage()
                });
            }
            responses.add(res);
        }
        return responses;
    }
}
