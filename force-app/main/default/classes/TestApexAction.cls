global with sharing class TestApexAction {

    global class Request {
        @InvocableVariable(required=true)
        global String message;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Test Apex Action'
        description='Simple test apex action'
    )
    global static List<Response> runAction(List<Request> requests) {

        List<Response> responses = new List<Response>();

        for(Request req : requests) {

            Response res = new Response();
            res.result = 'Received: ' + req.message;

            responses.add(res);
        }

        return responses;
    }
}