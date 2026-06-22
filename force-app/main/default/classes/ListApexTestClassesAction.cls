global with sharing class ListApexTestClassesAction {

    global class Request {
        @InvocableVariable(label='Name Filter')
        global String nameFilter;

        @InvocableVariable(label='Max Results')
        global Integer maxResults;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='List Apex Test Classes'
        description='List all @isTest Apex classes in the org by querying the Tooling API'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Integer lim = (req.maxResults != null && req.maxResults > 0) ? req.maxResults : 200;

                String soql = 'SELECT Id,Name,ApiVersion,LastModifiedDate FROM ApexClass WHERE Body LIKE \'%@isTest%\'';
                if (String.isNotBlank(req.nameFilter)) {
                    soql += ' AND Name LIKE \'%' + req.nameFilter.replace('\'', '') + '%\'';
                }
                soql += ' ORDER BY Name LIMIT ' + lim;

                String baseUrl  = Url.getOrgDomainUrl().toExternalForm();
                String endpoint = baseUrl + '/services/data/v60.0/tooling/query?q=' +
                                  EncodingUtil.urlEncode(soql, 'UTF-8');

                HttpRequest httpReq = new HttpRequest();
                httpReq.setEndpoint(endpoint);
                httpReq.setMethod('GET');
                httpReq.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
                httpReq.setHeader('Accept', 'application/json');
                httpReq.setTimeout(60000);

                HttpResponse httpRes = new Http().send(httpReq);

                if (httpRes.getStatusCode() == 200) {
                    Map<String, Object> parsed  = (Map<String, Object>) JSON.deserializeUntyped(httpRes.getBody());
                    List<Object>        records = (List<Object>) parsed.get('records');
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success'     => true,
                        'total_count' => parsed.get('totalSize'),
                        'classes'     => records
                    });
                } else {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'HTTP ' + httpRes.getStatusCode() + ': ' + httpRes.getBody()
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
