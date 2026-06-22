global with sharing class CreateCustomObjectAction {

    global class Request {
        @InvocableVariable(label='Object API Name (without __c)' required=true)
        global String objectApiName;

        @InvocableVariable(label='Object Label' required=true)
        global String objectLabel;

        @InvocableVariable(label='Object Plural Label')
        global String objectPluralLabel;

        @InvocableVariable(label='Description')
        global String description;

        @InvocableVariable(label='Name Field Label (default: Name)')
        global String nameFieldLabel;

        @InvocableVariable(label='Name Field Type (Text or AutoNumber, default: Text)')
        global String nameFieldType;

        @InvocableVariable(label='AutoNumber Format (e.g. OBJ-{0000}, required for AutoNumber type)')
        global String autoNumberFormat;

        @InvocableVariable(label='Sharing Model (ReadWrite/Read/Private, default: ReadWrite)')
        global String sharingModel;

        @InvocableVariable(label='Allow Reports (default: true)')
        global Boolean allowReports;

        @InvocableVariable(label='Allow Activities (default: true)')
        global Boolean allowActivities;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Create Custom Object'
        description='Create a new custom Salesforce object using the native Metadata API (async deployment)'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Metadata.CustomObject obj = new Metadata.CustomObject();
                obj.fullName     = req.objectApiName + '__c';
                obj.label        = req.objectLabel;
                obj.pluralLabel  = String.isNotBlank(req.objectPluralLabel)
                                   ? req.objectPluralLabel
                                   : req.objectLabel + 's';
                obj.description  = req.description;
                obj.sharingModel = String.isNotBlank(req.sharingModel)
                                   ? req.sharingModel
                                   : 'ReadWrite';
                obj.allowReports    = (req.allowReports    != false);
                obj.allowActivities = (req.allowActivities != false);

                Metadata.CustomField nameField = new Metadata.CustomField();
                nameField.fullName = obj.fullName + '.Name';
                nameField.label    = String.isNotBlank(req.nameFieldLabel) ? req.nameFieldLabel : 'Name';

                String nfType = String.isNotBlank(req.nameFieldType)
                                ? req.nameFieldType.toLowerCase().trim()
                                : 'text';

                if (nfType == 'autonumber') {
                    nameField.type_x        = 'AutoNumber';
                    nameField.displayFormat = String.isNotBlank(req.autoNumberFormat)
                                             ? req.autoNumberFormat
                                             : obj.fullName.removeEnd('__c') + '-{0000}';
                } else {
                    nameField.type_x   = 'Text';
                    nameField.length   = 80;
                    nameField.required = true;
                }
                obj.nameField = nameField;

                Metadata.DeployContainer mdContainer = new Metadata.DeployContainer();
                mdContainer.addMetadata(obj);
                Id jobId = Metadata.Operations.enqueueDeployment(mdContainer, null);

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'    => true,
                    'message'    => 'Custom object deployment queued successfully',
                    'objectName' => obj.fullName,
                    'jobId'      => jobId,
                    'note'       => 'Deployment is async. Object will be available once deployment completes.'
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
