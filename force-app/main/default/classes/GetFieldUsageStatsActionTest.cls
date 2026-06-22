@isTest
private class GetFieldUsageStatsActionTest {

    @TestSetup
    static void setup() {
        Account acc = new Account(Name = 'Field Usage Test', Phone = '555-1234');
        insert acc;
    }

    @isTest
    static void testGetFieldUsageStatsAccount() {
        GetFieldUsageStatsAction.Request req = new GetFieldUsageStatsAction.Request();
        req.objectName = 'Account';

        Test.startTest();
        List<GetFieldUsageStatsAction.Response> responses = GetFieldUsageStatsAction.runAction(
            new List<GetFieldUsageStatsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('fieldStats'));
        System.assertNotEquals(null, result.get('sampleSize'));
    }

    @isTest
    static void testGetFieldUsageStatsContact() {
        GetFieldUsageStatsAction.Request req = new GetFieldUsageStatsAction.Request();
        req.objectName = 'Contact';

        Test.startTest();
        List<GetFieldUsageStatsAction.Response> responses = GetFieldUsageStatsAction.runAction(
            new List<GetFieldUsageStatsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testInvalidObject() {
        GetFieldUsageStatsAction.Request req = new GetFieldUsageStatsAction.Request();
        req.objectName = 'NoSuchObject__xyz';

        Test.startTest();
        List<GetFieldUsageStatsAction.Response> responses = GetFieldUsageStatsAction.runAction(
            new List<GetFieldUsageStatsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
