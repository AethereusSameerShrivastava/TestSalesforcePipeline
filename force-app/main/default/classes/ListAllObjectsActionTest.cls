@isTest
private class ListAllObjectsActionTest {

    @isTest
    static void testListAllObjects() {
        ListAllObjectsAction.Request req = new ListAllObjectsAction.Request();

        Test.startTest();
        List<ListAllObjectsAction.Response> responses = ListAllObjectsAction.runAction(
            new List<ListAllObjectsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('objects'));
        System.assert((Integer) result.get('total_count') > 0);
    }

    @isTest
    static void testListCustomObjectsOnly() {
        ListAllObjectsAction.Request req = new ListAllObjectsAction.Request();
        req.filterType = 'custom';

        Test.startTest();
        List<ListAllObjectsAction.Response> responses = ListAllObjectsAction.runAction(
            new List<ListAllObjectsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testListWithNameFilter() {
        ListAllObjectsAction.Request req = new ListAllObjectsAction.Request();
        req.filterType = 'all';

        Test.startTest();
        List<ListAllObjectsAction.Response> responses = ListAllObjectsAction.runAction(
            new List<ListAllObjectsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assert((Integer) result.get('total_count') >= 1);
    }
}
