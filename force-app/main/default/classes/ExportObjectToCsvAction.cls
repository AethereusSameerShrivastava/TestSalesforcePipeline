global with sharing class ExportObjectToCsvAction {

    global class Request {
        @InvocableVariable(label='SOQL Query' required=true)
        global String soqlQuery;

        @InvocableVariable(label='Include Header Row (default: true)')
        global Boolean includeHeader;

        @InvocableVariable(label='Max Records (default: 2000)')
        global Integer maxRecords;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Export Object To CSV'
        description='Execute a SOQL query and return results serialized as a CSV string'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                Integer maxRecs = (req.maxRecords != null && req.maxRecords > 0) ? req.maxRecords : 2000;
                String q = req.soqlQuery.trim();
                if (!q.toLowerCase().contains(' limit ')) {
                    q += ' LIMIT ' + maxRecs;
                }

                List<SObject> records = Database.query(q);

                if (records.isEmpty()) {
                    res.result = JSON.serialize(new Map<String, Object>{
                        'success'      => true,
                        'record_count' => 0,
                        'csv'          => '',
                        'message'      => 'No records found'
                    });
                    responses.add(res);
                    continue;
                }

                Map<String, Object> firstRec = records[0].getPopulatedFieldsAsMap();
                List<String> headers = new List<String>(firstRec.keySet());
                headers.sort();

                List<String> lines = new List<String>();
                if (req.includeHeader != false) {
                    lines.add(String.join(headers, ','));
                }

                for (SObject rec : records) {
                    Map<String, Object> fields = rec.getPopulatedFieldsAsMap();
                    List<String> row = new List<String>();
                    for (String h : headers) {
                        Object val  = fields.get(h);
                        String cell = (val == null) ? '' : String.valueOf(val);
                        if (cell.contains(',') || cell.contains('"') || cell.contains('\n')) {
                            cell = '"' + cell.replace('"', '""') + '"';
                        }
                        row.add(cell);
                    }
                    lines.add(String.join(row, ','));
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success'      => true,
                    'record_count' => records.size(),
                    'column_count' => headers.size(),
                    'columns'      => headers,
                    'csv'          => String.join(lines, '\n')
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
