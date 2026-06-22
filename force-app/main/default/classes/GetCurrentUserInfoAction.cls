global with sharing class GetCurrentUserInfoAction {

    global class Request {
        @InvocableVariable(label='Placeholder')
        global String placeholder;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Current User Info'
        description='Get current running user information including profile and role'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                User u = [
                    SELECT Id, Username, Name, Email,
                           Profile.Name, UserRole.Name,
                           IsActive, UserType, LastLoginDate, CreatedDate
                    FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1
                ];
                res.result = JSON.serialize(new Map<String, Object>{
                    'success' => true,
                    'userId' => UserInfo.getUserId(),
                    'orgId'  => UserInfo.getOrganizationId(),
                    'user'   => u,
                    'timestamp' => String.valueOf(System.now())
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
