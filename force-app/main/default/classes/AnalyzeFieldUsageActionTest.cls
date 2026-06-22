@isTest
private class AnalyzeFieldUsageActionTest {

    @TestSetup
    static void setup() {
        Account acc = new Account(Name = 'Analyze Field Usage Test', Phone = '555-9999');
        insert acc;
    }

    @isTest
    static void testAnalyzeAccountNameField() {
        AnalyzeFieldUsageAction.Request req = new AnalyzeFieldUsageAction.Request();
        req.objectName = 'Account';
        req.fieldName  = 'Name';

        Test.startTest();
        List<AnalyzeFieldUsageAction.Response> responses = AnalyzeFieldUsageAction.runAction(
            new List<AnalyzeFieldUsageAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertEquals('Name', result.get('fieldName'));
        System.assertNotEquals(null, result.get('populationRate'));
    }

    @isTest
    static void testAnalyzeAccountPhoneField() {
        AnalyzeFieldUsageAction.Request req = new AnalyzeFieldUsageAction.Request();
        req.objectName = 'Account';
        req.fieldName  = 'Phone';

        Test.startTest();
        List<AnalyzeFieldUsageAction.Response> responses = AnalyzeFieldUsageAction.runAction(
            new List<AnalyzeFieldUsageAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testInvalidField() {
        AnalyzeFieldUsageAction.Request req = new AnalyzeFieldUsageAction.Request();
        req.objectName = 'Account';
        req.fieldName  = 'NonExistentField__xyz';

        Test.startTest();
        List<AnalyzeFieldUsageAction.Response> responses = AnalyzeFieldUsageAction.runAction(
            new List<AnalyzeFieldUsageAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
