global with sharing class ListProfilesAction {

    global class Request {
        @InvocableVariable(label='Name Filter')
        global String nameFilter;

        @InvocableVariable(label='User License Filter')
        global String userLicense;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='List Profiles'
        description='List all profiles in the org, optionally filtered by name or user license'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String q = 'SELECT Id, Name, Description, UserLicense.Name, UserType ' +
                           'FROM Profile';
                List<String> filters = new List<String>();
                if (String.isNotBlank(req.nameFilter)) {
                    filters.add('Name LIKE \'%' + String.escapeSingleQuotes(req.nameFilter) + '%\'');
                }
                if (String.isNotBlank(req.userLicense)) {
                    filters.add('UserLicense.Name LIKE \'%' + String.escapeSingleQuotes(req.userLicense) + '%\'');
                }
                if (!filters.isEmpty()) {
                    q += ' WHERE ' + String.join(filters, ' AND ');
                }
                q += ' ORDER BY Name';

                List<Profile> profiles = Database.query(q);
                List<Map<String, Object>> data = new List<Map<String, Object>>();
                for (Profile p : profiles) {
                    data.add(new Map<String, Object>{
                        'id'          => p.Id,
                        'name'        => p.Name,
                        'description' => p.Description,
                        'userLicense' => p.UserLicense.Name,
                        'userType'    => p.UserType
                    });
                }
                res.result = JSON.serialize(new Map<String, Object>{
                    'success'     => true,
                    'total_count' => data.size(),
                    'profiles'    => data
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
