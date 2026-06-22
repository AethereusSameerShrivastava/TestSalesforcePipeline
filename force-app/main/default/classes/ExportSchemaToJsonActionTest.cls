@isTest
private class ExportSchemaToJsonActionTest {

    @isTest
    static void testExportSingleObject() {
        ExportSchemaToJsonAction.Request req = new ExportSchemaToJsonAction.Request();
        req.objectNames = 'Account';

        Test.startTest();
        List<ExportSchemaToJsonAction.Response> responses = ExportSchemaToJsonAction.runAction(
            new List<ExportSchemaToJsonAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('schema'));
    }

    @isTest
    static void testExportMultipleObjects() {
        ExportSchemaToJsonAction.Request req = new ExportSchemaToJsonAction.Request();
        req.objectNames = 'Account,Contact,Opportunity';

        Test.startTest();
        List<ExportSchemaToJsonAction.Response> responses = ExportSchemaToJsonAction.runAction(
            new List<ExportSchemaToJsonAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testInvalidObject() {
        ExportSchemaToJsonAction.Request req = new ExportSchemaToJsonAction.Request();
        req.objectNames = 'FakeObject__xyz';

        Test.startTest();
        List<ExportSchemaToJsonAction.Response> responses = ExportSchemaToJsonAction.runAction(
            new List<ExportSchemaToJsonAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertNotEquals(null, result.get('success'));
    }
}
