global with sharing class GetDebugLogBodyAction {

    global class Request {
        @InvocableVariable(label='Log ID' required=true)
        global String logId;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Debug Log Body'
        description='Fetch the full text body of a specific Apex debug log by ID via Tooling API'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                List<ApexLog> logs = [
                    SELECT Id, LogUser.Name, StartTime, LogLength, Status, Operation
                    FROM ApexLog WHERE Id = :req.logId LIMIT 1
                ];
                if (logs.isEmpty()) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'Log not found: ' + req.logId
                    });
                    responses.add(res);
                    continue;
                }

                String baseUrl = Url.getOrgDomainUrl().toExternalForm();
                String endpoint = baseUrl + '/services/data/v60.0/tooling/sobjects/ApexLog/' + req.logId + '/Body';

                HttpRequest httpReq = new HttpRequest();
                httpReq.setEndpoint(endpoint);
                httpReq.setMethod('GET');
                httpReq.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
                httpReq.setTimeout(60000);

                HttpResponse httpRes = new Http().send(httpReq);

                if (httpRes.getStatusCode() == 200) {
                    String body = httpRes.getBody();
                    Boolean truncated = false;
                    if (body.length() > 30000) {
                        body = body.substring(0, 30000);
                        truncated = true;
                    }
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success'   => true,
                        'logId'     => req.logId,
                        'user'      => logs[0].LogUser.Name,
                        'startTime' => String.valueOf(logs[0].StartTime),
                        'status'    => logs[0].Status,
                        'operation' => logs[0].Operation,
                        'logLength' => logs[0].LogLength,
                        'truncated' => truncated,
                        'body'      => body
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
