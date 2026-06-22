global with sharing class CreateCustomLabelAction {

    global class Request {
        @InvocableVariable(label='Label API Name' required=true)
        global String labelApiName;

        @InvocableVariable(label='Label Value' required=true)
        global String labelValue;

        @InvocableVariable(label='Short Description')
        global String shortDescription;

        @InvocableVariable(label='Category')
        global String category;

        @InvocableVariable(label='Language (default: en_US)')
        global String language;

        @InvocableVariable(label='Protected (default: false)')
        global Boolean isProtected;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Create Custom Label'
        description='Create a new custom label using the native Metadata API (async deployment)'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Metadata.CustomLabel lbl = new Metadata.CustomLabel();
                lbl.fullName         = req.labelApiName;
                lbl.value            = req.labelValue;
                lbl.shortDescription = String.isNotBlank(req.shortDescription)
                                       ? req.shortDescription
                                       : req.labelApiName;
                lbl.language         = String.isNotBlank(req.language) ? req.language : 'en_US';
                lbl.protected_x      = (req.isProtected == true);
                if (String.isNotBlank(req.category)) {
                    lbl.categories = req.category;
                }

                Metadata.DeployContainer mdContainer = new Metadata.DeployContainer();
                mdContainer.addMetadata(lbl);
                Id jobId = Metadata.Operations.enqueueDeployment(mdContainer, null);

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'   => true,
                    'message'   => 'Custom label deployment queued successfully',
                    'labelName' => req.labelApiName,
                    'value'     => req.labelValue,
                    'jobId'     => jobId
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
