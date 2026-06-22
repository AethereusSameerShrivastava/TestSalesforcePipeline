global with sharing class CreateCustomFieldAction {

    global class Request {
        @InvocableVariable(label='Object API Name' required=true)
        global String objectApiName;

        @InvocableVariable(label='Field API Name (without __c)' required=true)
        global String fieldApiName;

        @InvocableVariable(label='Field Label' required=true)
        global String fieldLabel;

        @InvocableVariable(label='Field Type (Text/Number/Checkbox/Date/DateTime/Email/Phone/Url/Picklist/LongTextArea/Currency/Lookup)' required=true)
        global String fieldType;

        @InvocableVariable(label='Length (for Text/LongTextArea)')
        global Integer length;

        @InvocableVariable(label='Precision (for Number/Currency, total digits)')
        global Integer precision;

        @InvocableVariable(label='Scale (for Number/Currency, decimal places)')
        global Integer scale;

        @InvocableVariable(label='Required')
        global Boolean required;

        @InvocableVariable(label='Description')
        global String description;

        @InvocableVariable(label='Picklist Values (comma-separated, for Picklist type)')
        global String picklistValues;

        @InvocableVariable(label='Reference To Object (for Lookup type)')
        global String referenceToObject;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Create Custom Field'
        description='Create a custom field on any object using the native Metadata API (async deployment)'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Metadata.CustomField field = new Metadata.CustomField();
                field.fullName   = req.objectApiName + '.' + req.fieldApiName + '__c';
                field.label      = req.fieldLabel;
                field.description = req.description;

                String fType = req.fieldType.toLowerCase().trim();

                if (fType == 'text') {
                    field.type_x = 'Text';
                    field.length = (req.length != null && req.length > 0) ? req.length : 255;
                } else if (fType == 'longtextarea') {
                    field.type_x      = 'LongTextArea';
                    field.length      = (req.length != null && req.length > 0) ? req.length : 32768;
                    field.visibleLines = 5;
                } else if (fType == 'number') {
                    field.type_x    = 'Number';
                    field.precision = (req.precision != null) ? req.precision : 18;
                    field.scale     = (req.scale != null) ? req.scale : 0;
                } else if (fType == 'currency') {
                    field.type_x    = 'Currency';
                    field.precision = (req.precision != null) ? req.precision : 18;
                    field.scale     = (req.scale != null) ? req.scale : 2;
                } else if (fType == 'checkbox') {
                    field.type_x        = 'Checkbox';
                    field.defaultValue  = false;
                } else if (fType == 'date') {
                    field.type_x = 'Date';
                } else if (fType == 'datetime') {
                    field.type_x = 'DateTime';
                } else if (fType == 'email') {
                    field.type_x = 'Email';
                } else if (fType == 'phone') {
                    field.type_x = 'Phone';
                } else if (fType == 'url') {
                    field.type_x = 'Url';
                } else if (fType == 'picklist') {
                    field.type_x = 'Picklist';
                    Metadata.ValueSet vs                     = new Metadata.ValueSet();
                    Metadata.ValueSetValuesDefinition vsDef  = new Metadata.ValueSetValuesDefinition();
                    vsDef.sorted = false;
                    List<Metadata.CustomValue> cvList = new List<Metadata.CustomValue>();
                    if (String.isNotBlank(req.picklistValues)) {
                        Boolean isFirst = true;
                        for (String val : req.picklistValues.split(',')) {
                            Metadata.CustomValue cv = new Metadata.CustomValue();
                            cv.fullName   = val.trim();
                            cv.label      = val.trim();
                            cv.isActive   = true;
                            cv.default_x  = isFirst;
                            cvList.add(cv);
                            isFirst = false;
                        }
                    }
                    vsDef.value          = cvList;
                    vs.valueSetDefinition = vsDef;
                    field.valueSet        = vs;
                } else if (fType == 'lookup') {
                    field.type_x           = 'Lookup';
                    field.referenceTo      = req.referenceToObject;
                    field.relationshipName = req.fieldApiName;
                    field.relationshipLabel = req.fieldLabel;
                } else {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'error'   => 'Unsupported field type: ' + req.fieldType +
                                     '. Supported: Text, Number, Checkbox, Date, DateTime, Email, Phone, Url, Picklist, LongTextArea, Currency, Lookup'
                    });
                    responses.add(res);
                    continue;
                }

                if (req.required == true && fType != 'checkbox') {
                    field.required = true;
                }

                Metadata.DeployContainer mdContainer = new Metadata.DeployContainer();
                mdContainer.addMetadata(field);
                Id jobId = Metadata.Operations.enqueueDeployment(mdContainer, null);

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'   => true,
                    'message'   => 'Custom field deployment queued successfully',
                    'fieldName' => field.fullName,
                    'jobId'     => jobId,
                    'note'      => 'Deployment is async. Field will be available once deployment completes.'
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
