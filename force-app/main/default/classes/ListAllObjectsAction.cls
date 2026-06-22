global with sharing class ListAllObjectsAction {

    global class Request {
        @InvocableVariable(label='Filter Type (all, custom, standard)')
        global String filterType;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='List All Objects'
        description='List all Salesforce objects in the org, optionally filtered by custom or standard'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String filter = String.isBlank(req.filterType) ? 'all' : req.filterType.toLowerCase();
                List<Map<String, Object>> objects = new List<Map<String, Object>>();

                for (Schema.SObjectType objType : Schema.getGlobalDescribe().values()) {
                    Schema.DescribeSObjectResult d = objType.getDescribe();
                    if (filter == 'custom'   && !d.isCustom())   continue;
                    if (filter == 'standard' &&  d.isCustom())   continue;
                    objects.add(new Map<String, Object>{
                        'name'        => d.getName(),
                        'label'       => d.getLabel(),
                        'isCustom'    => d.isCustom(),
                        'isQueryable' => d.isQueryable(),
                        'keyPrefix'   => d.getKeyPrefix()
                    });
                }
                res.result = JSON.serialize(new Map<String, Object>{
                    'success'     => true,
                    'total_count' => objects.size(),
                    'filter'      => filter,
                    'objects'     => objects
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
