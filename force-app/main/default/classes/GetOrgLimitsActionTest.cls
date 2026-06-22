@isTest
private class GetOrgLimitsActionTest {

    @isTest
    static void testGetOrgLimits() {
        GetOrgLimitsAction.Request req = new GetOrgLimitsAction.Request();

        Test.startTest();
        List<GetOrgLimitsAction.Response> responses = GetOrgLimitsAction.runAction(
            new List<GetOrgLimitsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));

        Map<String, Object> limits = (Map<String, Object>) result.get('limits');
        System.assertNotEquals(null, limits);
        System.assertNotEquals(null, limits.get('SoqlQueries'));
        System.assertNotEquals(null, limits.get('HeapSize'));
        System.assertNotEquals(null, limits.get('CpuTime'));
        System.assertNotEquals(null, limits.get('DmlRows'));
    }
}
