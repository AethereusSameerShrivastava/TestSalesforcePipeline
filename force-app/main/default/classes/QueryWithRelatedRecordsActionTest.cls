@isTest
private class QueryWithRelatedRecordsActionTest {

    @TestSetup
    static void setup() {
        Account acc = new Account(Name = 'Parent Account QWRR');
        insert acc;
        Contact con = new Contact(
            LastName = 'Test Contact QWRR',
            AccountId = acc.Id
        );
        insert con;
    }

    @isTest
    static void testParentWithChildren() {
        QueryWithRelatedRecordsAction.Request req = new QueryWithRelatedRecordsAction.Request();
        req.parentObject     = 'Account';
        req.parentFields     = 'Id, Name';
        req.childObject      = 'Contact';
        req.childFields      = 'Id, LastName';
        req.relationshipName = 'Contacts';
        req.whereClause      = 'Name = \'Parent Account QWRR\'';
        req.recordLimit      = 1;

        Test.startTest();
        List<QueryWithRelatedRecordsAction.Response> responses = QueryWithRelatedRecordsAction.runAction(
            new List<QueryWithRelatedRecordsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('records'));
    }

    @isTest
    static void testInvalidQuery() {
        QueryWithRelatedRecordsAction.Request req = new QueryWithRelatedRecordsAction.Request();
        req.parentObject     = 'Account';
        req.childFields      = 'BadFieldXYZ__nonexistent';
        req.relationshipName = 'Contacts';

        Test.startTest();
        List<QueryWithRelatedRecordsAction.Response> responses = QueryWithRelatedRecordsAction.runAction(
            new List<QueryWithRelatedRecordsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
