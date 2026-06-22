@isTest
private class FindUnusedFieldsActionTest {

    @TestSetup
    static void setup() {
        Account acc = new Account(Name = 'Unused Fields Test');
        insert acc;
    }

    @isTest
    static void testFindUnusedFieldsAccount() {
        FindUnusedFieldsAction.Request req = new FindUnusedFieldsAction.Request();
        req.objectName = 'Account';

        Test.startTest();
        List<FindUnusedFieldsAction.Response> responses = FindUnusedFieldsAction.runAction(
            new List<FindUnusedFieldsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('unusedFields'));
    }

    @isTest
    static void testFindUnusedFieldsContact() {
        FindUnusedFieldsAction.Request req = new FindUnusedFieldsAction.Request();
        req.objectName = 'Contact';

        Test.startTest();
        List<FindUnusedFieldsAction.Response> responses = FindUnusedFieldsAction.runAction(
            new List<FindUnusedFieldsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testInvalidObject() {
        FindUnusedFieldsAction.Request req = new FindUnusedFieldsAction.Request();
        req.objectName = 'NoSuchObject__xyz';

        Test.startTest();
        List<FindUnusedFieldsAction.Response> responses = FindUnusedFieldsAction.runAction(
            new List<FindUnusedFieldsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
