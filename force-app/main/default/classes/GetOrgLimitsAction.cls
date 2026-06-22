global with sharing class GetOrgLimitsAction {

    global class Request {
        @InvocableVariable(label='Placeholder')
        global String placeholder;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Org Limits'
        description='Get Salesforce org limits including API calls, SOQL queries, DML rows, and heap size'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Map<String, Object> limits = new Map<String, Object>{
                    'DailyApiRequests' => new Map<String, Object>{
                        'used' => Limits.getDmlStatements(),
                        'max'  => Limits.getLimitDmlStatements()
                    },
                    'SoqlQueries' => new Map<String, Object>{
                        'used' => Limits.getQueries(),
                        'max'  => Limits.getLimitQueries()
                    },
                    'SoqlQueryRows' => new Map<String, Object>{
                        'used' => Limits.getQueryRows(),
                        'max'  => Limits.getLimitQueryRows()
                    },
                    'DmlRows' => new Map<String, Object>{
                        'used' => Limits.getDmlRows(),
                        'max'  => Limits.getLimitDmlRows()
                    },
                    'HeapSize' => new Map<String, Object>{
                        'used' => Limits.getHeapSize(),
                        'max'  => Limits.getLimitHeapSize()
                    },
                    'CpuTime' => new Map<String, Object>{
                        'used' => Limits.getCpuTime(),
                        'max'  => Limits.getLimitCpuTime()
                    },
                    'Callouts' => new Map<String, Object>{
                        'used' => Limits.getCallouts(),
                        'max'  => Limits.getLimitCallouts()
                    },
                    'FutureCalls' => new Map<String, Object>{
                        'used' => Limits.getFutureCalls(),
                        'max'  => Limits.getLimitFutureCalls()
                    }
                };
                res.result = JSON.serialize(new Map<String, Object>{
                    'success' => true,
                    'limits'  => limits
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
