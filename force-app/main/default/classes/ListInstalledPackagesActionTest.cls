@isTest
private class ListInstalledPackagesActionTest {

    @isTest
    static void testListInstalledPackages() {
        ListInstalledPackagesAction.Request req = new ListInstalledPackagesAction.Request();

        Test.startTest();
        List<ListInstalledPackagesAction.Response> responses = ListInstalledPackagesAction.runAction(
            new List<ListInstalledPackagesAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('packages'));
        System.assertNotEquals(null, result.get('total_count'));
    }
}
