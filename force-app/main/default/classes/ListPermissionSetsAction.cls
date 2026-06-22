global with sharing class ListPermissionSetsAction {

    global class Request {
        @InvocableVariable(label='Name Filter')
        global String nameFilter;

        @InvocableVariable(label='Include Profile-Owned Permission Sets')
        global Boolean includeProfileOwned;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='List Permission Sets'
        description='List all permission sets in the org, excluding profile-owned by default'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String q = 'SELECT Id, Name, Label, Description, IsOwnedByProfile, NamespacePrefix, Type ' +
                           'FROM PermissionSet';
                List<String> filters = new List<String>();

                if (req.includeProfileOwned != true) {
                    filters.add('IsOwnedByProfile = false');
                }
                if (String.isNotBlank(req.nameFilter)) {
                    filters.add(
                        '(Name LIKE \'%' + String.escapeSingleQuotes(req.nameFilter) + '%\'' +
                        ' OR Label LIKE \'%' + String.escapeSingleQuotes(req.nameFilter) + '%\')'
                    );
                }
                if (!filters.isEmpty()) {
                    q += ' WHERE ' + String.join(filters, ' AND ');
                }
                q += ' ORDER BY Label';

                List<PermissionSet> permSets = Database.query(q);
                List<Map<String, Object>> data = new List<Map<String, Object>>();
                for (PermissionSet ps : permSets) {
                    data.add(new Map<String, Object>{
                        'id'               => ps.Id,
                        'name'             => ps.Name,
                        'label'            => ps.Label,
                        'description'      => ps.Description,
                        'namespacePrefix'  => ps.NamespacePrefix,
                        'type'             => ps.Type,
                        'isOwnedByProfile' => ps.IsOwnedByProfile
                    });
                }
                res.result = JSON.serialize(new Map<String, Object>{
                    'success'         => true,
                    'total_count'     => data.size(),
                    'permission_sets' => data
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
