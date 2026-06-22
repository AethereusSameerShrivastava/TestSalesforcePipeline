@isTest
private class SoqlQueryActionTest {

    @TestSetup
    static void setup() {
        Account acc = new Account(Name = 'Test Account SOQL');
        insert acc;
    }

    @isTest
    static void testDirectQuery() {
        SoqlQueryAction.Request req = new SoqlQueryAction.Request();
        req.query = 'SELECT Id, Name FROM Account WHERE Name = \'Test Account SOQL\' LIMIT 1';

        Test.startTest();
        List<SoqlQueryAction.Response> responses = SoqlQueryAction.runAction(
            new List<SoqlQueryAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertEquals(1, (Integer) result.get('totalSize'));
    }

    @isTest
    static void testQueryWithLimit() {
        SoqlQueryAction.Request req = new SoqlQueryAction.Request();
        req.query = 'SELECT Id FROM Account';
        req.recordLimit = 5;

        Test.startTest();
        List<SoqlQueryAction.Response> responses = SoqlQueryAction.runAction(
            new List<SoqlQueryAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        System.assertNotEquals(null, responses[0].result);
    }

    @isTest
    static void testInvalidQuery() {
        SoqlQueryAction.Request req = new SoqlQueryAction.Request();
        req.query = 'SELECT InvalidField FROM Account';

        Test.startTest();
        List<SoqlQueryAction.Response> responses = SoqlQueryAction.runAction(
            new List<SoqlQueryAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
