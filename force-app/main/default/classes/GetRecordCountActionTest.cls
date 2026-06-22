@isTest
private class GetRecordCountActionTest {

    @TestSetup
    static void setup() {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            accounts.add(new Account(Name = 'Count Test Account ' + i));
        }
        insert accounts;
    }

    @isTest
    static void testCountAllRecords() {
        GetRecordCountAction.Request req = new GetRecordCountAction.Request();
        req.objectName = 'Account';

        Test.startTest();
        List<GetRecordCountAction.Response> responses = GetRecordCountAction.runAction(
            new List<GetRecordCountAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assert((Integer) result.get('count') >= 5);
    }

    @isTest
    static void testCountWithWhereClause() {
        GetRecordCountAction.Request req = new GetRecordCountAction.Request();
        req.objectName   = 'Account';
        req.whereClause  = 'Name LIKE \'Count Test Account%\'';

        Test.startTest();
        List<GetRecordCountAction.Response> responses = GetRecordCountAction.runAction(
            new List<GetRecordCountAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertEquals(5, (Integer) result.get('count'));
    }

    @isTest
    static void testInvalidObject() {
        GetRecordCountAction.Request req = new GetRecordCountAction.Request();
        req.objectName = 'NonExistentObject__xyz';

        Test.startTest();
        List<GetRecordCountAction.Response> responses = GetRecordCountAction.runAction(
            new List<GetRecordCountAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
