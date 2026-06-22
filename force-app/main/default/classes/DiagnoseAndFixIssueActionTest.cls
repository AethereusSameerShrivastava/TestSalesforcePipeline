@isTest
private class DiagnoseAndFixIssueActionTest {

    @isTest
    static void testDiagnosePermissionIssue() {
        DiagnoseAndFixIssueAction.Request req = new DiagnoseAndFixIssueAction.Request();
        req.issueType   = 'permission';
        req.description = 'test';
        req.objectName  = 'Account';

        Test.startTest();
        List<DiagnoseAndFixIssueAction.Response> responses = DiagnoseAndFixIssueAction.runAction(
            new List<DiagnoseAndFixIssueAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('diagnosis'));
    }

    @isTest
    static void testDiagnoseTriggerIssue() {
        DiagnoseAndFixIssueAction.Request req = new DiagnoseAndFixIssueAction.Request();
        req.issueType  = 'trigger';
        req.objectName = 'Account';

        Test.startTest();
        List<DiagnoseAndFixIssueAction.Response> responses = DiagnoseAndFixIssueAction.runAction(
            new List<DiagnoseAndFixIssueAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testDiagnoseValidationIssue() {
        DiagnoseAndFixIssueAction.Request req = new DiagnoseAndFixIssueAction.Request();
        req.issueType  = 'validation';
        req.objectName = 'Account';

        Test.startTest();
        List<DiagnoseAndFixIssueAction.Response> responses = DiagnoseAndFixIssueAction.runAction(
            new List<DiagnoseAndFixIssueAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testUnknownIssueType() {
        DiagnoseAndFixIssueAction.Request req = new DiagnoseAndFixIssueAction.Request();
        req.issueType = 'unknown_xyz';

        Test.startTest();
        List<DiagnoseAndFixIssueAction.Response> responses = DiagnoseAndFixIssueAction.runAction(
            new List<DiagnoseAndFixIssueAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertNotEquals(null, result.get('success'));
    }
}
