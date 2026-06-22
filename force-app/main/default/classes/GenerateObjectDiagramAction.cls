global with sharing class GenerateObjectDiagramAction {

    global class Request {
        @InvocableVariable(label='Object Names (comma-separated)' required=true)
        global String objectNames;
    }

    global class Response {
        @InvocableVariable
        global String result;
    }

    @InvocableMethod(
        label='Generate Object Diagram'
        description='Generate a text-based relationship diagram showing connections between Salesforce objects'
    )
    global static List<Response> runAction(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            try {
                List<String> names = req.objectNames.split(',');
                Set<String> nameSet = new Set<String>();
                for (String n : names) nameSet.add(n.trim());

                List<Map<String, Object>> nodes = new List<Map<String, Object>>();
                List<Map<String, Object>> edges = new List<Map<String, Object>>();

                for (String objName : nameSet) {
                    Schema.SObjectType objType = Schema.getGlobalDescribe().get(objName.trim());
                    if (objType == null) continue;

                    Schema.DescribeSObjectResult d = objType.getDescribe();
                    nodes.add(new Map<String, Object>{
                        'id'       => d.getName(),
                        'label'    => d.getLabel(),
                        'isCustom' => d.isCustom()
                    });

                    for (Schema.SObjectField f : d.fields.getMap().values()) {
                        Schema.DescribeFieldResult fd = f.getDescribe();
                        Schema.DisplayType ft = fd.getType();
                        if (ft == Schema.DisplayType.REFERENCE) {
                            for (Schema.SObjectType ref : fd.getReferenceTo()) {
                                String refName = String.valueOf(ref);
                                edges.add(new Map<String, Object>{
                                    'from'         => d.getName(),
                                    'to'           => refName,
                                    'field'        => fd.getName(),
                                    'type'         => ft.name(),
                                    'inDiagram'    => nameSet.contains(refName)
                                });
                            }
                        }
                    }
                }

                // Build simple text diagram
                List<String> diagramLines = new List<String>{'Object Relationship Diagram', '========================='};
                for (Map<String, Object> edge : edges) {
                    String arrow = edge.get('type') == 'MASTERDETAIL' ? ' ===[MD]===> ' : ' ---[LU]---> ';
                    diagramLines.add(edge.get('from') + '.' + edge.get('field') + arrow + edge.get('to'));
                }

                res.result = JSON.serialize(new Map<String, Object>{
                    'success' => true,
                    'nodes'   => nodes,
                    'edges'   => edges,
                    'diagram' => String.join(diagramLines, '\n')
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
