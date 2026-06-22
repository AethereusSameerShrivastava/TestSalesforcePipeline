@isTest
private class ListMetadataActionTest {

    @isTest
    static void testListApexClasses() {
        ListMetadataAction.Request req = new ListMetadataAction.Request();
        req.metadataType = 'ApexClass';
        req.recordLimit  = 10;

        Test.startTest();
        List<ListMetadataAction.Response> responses = ListMetadataAction.runAction(
            new List<ListMetadataAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertEquals('ApexClass', result.get('metadataType'));
        System.assertNotEquals(null, result.get('items'));
    }

    @isTest
    static void testListApexTriggers() {
        ListMetadataAction.Request req = new ListMetadataAction.Request();
        req.metadataType = 'ApexTrigger';

        Test.startTest();
        List<ListMetadataAction.Response> responses = ListMetadataAction.runAction(
            new List<ListMetadataAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testListWithNameFilter() {
        ListMetadataAction.Request req = new ListMetadataAction.Request();
        req.metadataType = 'ApexClass';
        req.namePattern  = 'ListMetadataAction';

        Test.startTest();
        List<ListMetadataAction.Response> responses = ListMetadataAction.runAction(
            new List<ListMetadataAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testUnsupportedType() {
        ListMetadataAction.Request req = new ListMetadataAction.Request();
        req.metadataType = 'UnknownType';

        Test.startTest();
        List<ListMetadataAction.Response> responses = ListMetadataAction.runAction(
            new List<ListMetadataAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
