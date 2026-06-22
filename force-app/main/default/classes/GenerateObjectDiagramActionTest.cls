@isTest
private class GenerateObjectDiagramActionTest {

    @isTest
    static void testGenerateDiagramForAccount() {
        GenerateObjectDiagramAction.Request req = new GenerateObjectDiagramAction.Request();
        req.objectNames = 'Account';

        Test.startTest();
        List<GenerateObjectDiagramAction.Response> responses = GenerateObjectDiagramAction.runAction(
            new List<GenerateObjectDiagramAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('diagram'));
        System.assertEquals('Account', result.get('object'));
    }

    @isTest
    static void testGenerateDiagramWithDepth() {
        GenerateObjectDiagramAction.Request req = new GenerateObjectDiagramAction.Request();
        req.objectNames = 'Opportunity';

        Test.startTest();
        List<GenerateObjectDiagramAction.Response> responses = GenerateObjectDiagramAction.runAction(
            new List<GenerateObjectDiagramAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testInvalidObject() {
        GenerateObjectDiagramAction.Request req = new GenerateObjectDiagramAction.Request();
        req.objectNames = 'FakeObject__xyz';

        Test.startTest();
        List<GenerateObjectDiagramAction.Response> responses = GenerateObjectDiagramAction.runAction(
            new List<GenerateObjectDiagramAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
