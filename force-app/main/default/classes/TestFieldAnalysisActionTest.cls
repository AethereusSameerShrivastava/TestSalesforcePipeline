@isTest
private class TestFieldAnalysisActionTest {

    @isTest
    static void testAnalyzeAccountTextField() {
        TestFieldAnalysisAction.Request req = new TestFieldAnalysisAction.Request();
        req.objectName = 'Account';
        req.fieldName  = 'Name';

        Test.startTest();
        List<TestFieldAnalysisAction.Response> responses = TestFieldAnalysisAction.runAction(
            new List<TestFieldAnalysisAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('fieldType'));
        System.assertNotEquals(null, result.get('isRequired'));
    }

    @isTest
    static void testAnalyzePicklistField() {
        // LeadSource is a standard picklist on Account
        TestFieldAnalysisAction.Request req = new TestFieldAnalysisAction.Request();
        req.objectName = 'Account';
        req.fieldName  = 'AccountSource';

        Test.startTest();
        List<TestFieldAnalysisAction.Response> responses = TestFieldAnalysisAction.runAction(
            new List<TestFieldAnalysisAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testAnalyzeInvalidField() {
        TestFieldAnalysisAction.Request req = new TestFieldAnalysisAction.Request();
        req.objectName = 'Account';
        req.fieldName  = 'NonExistentField__xyz';

        Test.startTest();
        List<TestFieldAnalysisAction.Response> responses = TestFieldAnalysisAction.runAction(
            new List<TestFieldAnalysisAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }

    @isTest
    static void testAnalyzeInvalidObject() {
        TestFieldAnalysisAction.Request req = new TestFieldAnalysisAction.Request();
        req.objectName = 'FakeObject__xyz';
        req.fieldName  = 'Name';

        Test.startTest();
        List<TestFieldAnalysisAction.Response> responses = TestFieldAnalysisAction.runAction(
            new List<TestFieldAnalysisAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
