global with sharing class ListMetadataAction {

    global class Request {
        @InvocableVariable(label='Metadata Type (ApexClass/ApexTrigger/Flow/CustomObject/PermissionSet/StaticResource)' required=true)
        global String metadataType;

        @InvocableVariable(label='Name Pattern (supports % wildcard)')
        global String namePattern;

        @InvocableVariable(label='Limit')
        global Integer recordLimit;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='List Metadata'
        description='List Salesforce metadata of a specific type (ApexClass, ApexTrigger, Flow, CustomObject, PermissionSet, StaticResource)'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Integer lim = (req.recordLimit != null && req.recordLimit > 0) ? req.recordLimit : 100;
                String pattern = String.isBlank(req.namePattern) ? '%' :
                    req.namePattern.replace('*', '%').replace('?', '_');
                String type = req.metadataType.toLowerCase().trim();
                List<SObject> records;
                String q;

                if (type == 'apexclass' || type == 'apex' || type == 'class') {
                    q = 'SELECT Id, Name, ApiVersion, Status, LengthWithoutComments FROM ApexClass';
                    if (pattern != '%') q += ' WHERE Name LIKE \'' + String.escapeSingleQuotes(pattern) + '\'';
                    q += ' ORDER BY Name LIMIT ' + lim;
                    records = Database.query(q);

                } else if (type == 'apextrigger' || type == 'trigger') {
                    q = 'SELECT Id, Name, TableEnumOrId, Status, ApiVersion FROM ApexTrigger';
                    if (pattern != '%') q += ' WHERE Name LIKE \'' + String.escapeSingleQuotes(pattern) + '\'';
                    q += ' ORDER BY Name LIMIT ' + lim;
                    records = Database.query(q);

                } else if (type == 'flow') {
                    q = 'SELECT Id, ApiName, Label, ProcessType, Status FROM FlowDefinitionView';
                    if (pattern != '%') q += ' WHERE ApiName LIKE \'' + String.escapeSingleQuotes(pattern) + '\'';
                    q += ' ORDER BY Label LIMIT ' + lim;
                    records = Database.query(q);

                } else if (type == 'permissionset' || type == 'permset') {
                    q = 'SELECT Id, Name, Label, Description FROM PermissionSet WHERE IsOwnedByProfile = false';
                    if (pattern != '%') q += ' AND Name LIKE \'' + String.escapeSingleQuotes(pattern) + '\'';
                    q += ' ORDER BY Name LIMIT ' + lim;
                    records = Database.query(q);

                } else if (type == 'staticresource' || type == 'static') {
                    q = 'SELECT Id, Name, ContentType, BodyLength FROM StaticResource';
                    if (pattern != '%') q += ' WHERE Name LIKE \'' + String.escapeSingleQuotes(pattern) + '\'';
                    q += ' ORDER BY Name LIMIT ' + lim;
                    records = Database.query(q);

                } else if (type == 'customobject' || type == 'object') {
                    q = 'SELECT QualifiedApiName, Label, PluralLabel FROM EntityDefinition WHERE IsCustomizable = true';
                    if (pattern != '%') q += ' AND QualifiedApiName LIKE \'' + String.escapeSingleQuotes(pattern) + '\'';
                    q += ' ORDER BY QualifiedApiName LIMIT ' + lim;
                    records = Database.query(q);

                } else {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'Unsupported metadata type: ' + req.metadataType +
                                     '. Supported: ApexClass, ApexTrigger, Flow, CustomObject, PermissionSet, StaticResource'
                    });
                    responses.add(res);
                    continue;
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'       => true,
                    'metadata_type' => req.metadataType,
                    'total_size'    => records.size(),
                    'pattern'       => req.namePattern,
                    'records'       => records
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
