global with sharing class GetApexTestCoverageAction {

    global class Request {
        @InvocableVariable(label='Class Name Filter')
        global String className;

        @InvocableVariable(label='Min Coverage Percent (show only classes above this)')
        global Integer minCoveragePercent;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Get Apex Test Coverage'
        description='Get test coverage percentage per class or org-wide summary from ApexCodeCoverageAggregate'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                String q = 'SELECT ApexClassOrTriggerId, ApexClassOrTrigger.Name, ' +
                           'NumLinesCovered, NumLinesUncovered ' +
                           'FROM ApexCodeCoverageAggregate';

                if (String.isNotBlank(req.className)) {
                    q += ' WHERE ApexClassOrTrigger.Name LIKE \'%' +
                         String.escapeSingleQuotes(req.className) + '%\'';
                }
                q += ' ORDER BY ApexClassOrTrigger.Name';

                List<ApexCodeCoverageAggregate> coverageList = Database.query(q);

                List<Map<String, Object>> results = new List<Map<String, Object>>();
                Integer totalCovered   = 0;
                Integer totalUncovered = 0;
                Integer threshold = (req.minCoveragePercent != null) ? req.minCoveragePercent : 0;

                for (ApexCodeCoverageAggregate cov : coverageList) {
                    Integer total = cov.NumLinesCovered + cov.NumLinesUncovered;
                    Decimal pct = (total > 0)
                        ? (Decimal.valueOf(cov.NumLinesCovered) / total * 100).setScale(1)
                        : 0;
                    totalCovered   += cov.NumLinesCovered;
                    totalUncovered += cov.NumLinesUncovered;

                    if (pct >= threshold) {
                        results.add(new Map<String, Object>{
                            'className'   => cov.ApexClassOrTrigger.Name,
                            'covered'     => cov.NumLinesCovered,
                            'uncovered'   => cov.NumLinesUncovered,
                            'totalLines'  => total,
                            'coveragePct' => pct
                        });
                    }
                }

                Integer grandTotal  = totalCovered + totalUncovered;
                Decimal orgWidePct  = (grandTotal > 0)
                    ? (Decimal.valueOf(totalCovered) / grandTotal * 100).setScale(1)
                    : 0;

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'          => true,
                    'classes'          => results,
                    'class_count'      => results.size(),
                    'org_coverage_pct' => orgWidePct,
                    'total_covered'    => totalCovered,
                    'total_uncovered'  => totalUncovered,
                    'total_lines'      => grandTotal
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
