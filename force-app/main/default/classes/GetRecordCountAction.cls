global with sharing class GetRecordCountAction {

    global class Request {
        @InvocableVariable(label='Object Name' required=true)
        global String objectName;

        @InvocableVariable(label='Where Clause')
        global String whereClause;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Record Count'
        description='Get the count of records for a Salesforce object with optional filter'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String q = 'SELECT COUNT() FROM ' + req.objectName;
                if (String.isNotBlank(req.whereClause)) {
                    q += ' WHERE ' + req.whereClause;
                }
                Integer cnt = Database.countQuery(q);
                res.result = JSON.serialize(new Map<String, Object>{
                    'success'     => true,
                    'objectName'  => req.objectName,
                    'count'       => cnt,
                    'whereClause' => req.whereClause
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
