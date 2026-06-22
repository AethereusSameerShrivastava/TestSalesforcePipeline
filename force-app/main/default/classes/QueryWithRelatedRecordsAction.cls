global with sharing class QueryWithRelatedRecordsAction {

    global class Request {
        @InvocableVariable(label='Parent Object' required=true)
        global String parentObject;

        @InvocableVariable(label='Parent Fields')
        global String parentFields;

        @InvocableVariable(label='Child Object' required=true)
        global String childObject;

        @InvocableVariable(label='Child Fields')
        global String childFields;

        @InvocableVariable(label='Relationship Name' required=true)
        global String relationshipName;

        @InvocableVariable(label='Where Clause')
        global String whereClause;

        @InvocableVariable(label='Limit')
        global Integer recordLimit;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Query With Related Records'
        description='Execute a parent-child SOQL query with a subquery for related records'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String pFields = String.isNotBlank(req.parentFields) ? req.parentFields : 'Id, Name';
                String cFields = String.isNotBlank(req.childFields)  ? req.childFields  : 'Id, Name';
                Integer lim    = (req.recordLimit != null)            ? req.recordLimit  : 100;

                String q = 'SELECT ' + pFields +
                           ', (SELECT ' + cFields + ' FROM ' + req.relationshipName + ')' +
                           ' FROM ' + req.parentObject;
                if (String.isNotBlank(req.whereClause)) {
                    q += ' WHERE ' + req.whereClause;
                }
                q += ' LIMIT ' + lim;

                List<SObject> records = Database.query(q);
                res.result = JSON.serialize(new Map<String, Object>{
                    'success'   => true,
                    'totalSize' => records.size(),
                    'records'   => records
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
