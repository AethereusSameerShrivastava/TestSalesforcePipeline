@isTest
private class AnalyzeObjectDependenciesActionTest {

    @isTest
    static void testAnalyzeAccountDependencies() {
        AnalyzeObjectDependenciesAction.Request req = new AnalyzeObjectDependenciesAction.Request();
        req.objectName = 'Account';

        Test.startTest();
        List<AnalyzeObjectDependenciesAction.Response> responses = AnalyzeObjectDependenciesAction.runAction(
            new List<AnalyzeObjectDependenciesAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertEquals('Account', result.get('object'));
        System.assertNotEquals(null, result.get('lookupReferences'));
        System.assertNotEquals(null, result.get('triggers'));
    }

    @isTest
    static void testAnalyzeContactDependencies() {
        AnalyzeObjectDependenciesAction.Request req = new AnalyzeObjectDependenciesAction.Request();
        req.objectName = 'Contact';

        Test.startTest();
        List<AnalyzeObjectDependenciesAction.Response> responses = AnalyzeObjectDependenciesAction.runAction(
            new List<AnalyzeObjectDependenciesAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testInvalidObject() {
        AnalyzeObjectDependenciesAction.Request req = new AnalyzeObjectDependenciesAction.Request();
        req.objectName = 'FakeObject__xyz';

        Test.startTest();
        List<AnalyzeObjectDependenciesAction.Response> responses = AnalyzeObjectDependenciesAction.runAction(
            new List<AnalyzeObjectDependenciesAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
