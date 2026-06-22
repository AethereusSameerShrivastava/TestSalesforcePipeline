global with sharing class ListInstalledPackagesAction {

    global class Request {
        @InvocableVariable(label='Placeholder')
        global String placeholder;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='List Installed Packages'
        description='List all installed managed packages in the org via PackageLicense'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                List<PackageLicense> packages = [
                    SELECT Id, NamespacePrefix, Status, AllowedLicenses,
                           UsedLicenses, ExpirationDate
                    FROM PackageLicense
                    ORDER BY NamespacePrefix
                ];
                res.result = JSON.serialize(new Map<String, Object>{
                    'success'     => true,
                    'total_count' => packages.size(),
                    'packages'    => packages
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
