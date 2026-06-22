global with sharing class GetOrgInfoAction {

    global class Request {
        @InvocableVariable(label='Placeholder')
        global String placeholder;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Org Info'
        description='Get Salesforce org information including type, instance, and sandbox status'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Organization org = [
                    SELECT Id, Name, OrganizationType, InstanceName,
                           IsSandbox, TrialExpirationDate, NamespacePrefix,
                           DefaultAccountAccess
                    FROM Organization LIMIT 1
                ];
                res.result = JSON.serialize(new Map<String, Object>{
                    'success' => true,
                    'org' => org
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
