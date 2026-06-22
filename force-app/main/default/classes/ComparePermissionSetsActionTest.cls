@isTest
private class ComparePermissionSetsActionTest {

    @isTest
    static void testCompareTwoPermSets() {
        List<PermissionSet> permSets = [
            SELECT Id, Name FROM PermissionSet
            WHERE IsOwnedByProfile = false
            LIMIT 2
        ];

        if (permSets.size() < 2) {
            System.assert(true, 'Not enough permission sets to compare — skipped.');
            return;
        }

        ComparePermissionSetsAction.Request req = new ComparePermissionSetsAction.Request();
        req.permSetName1 = permSets[0].Name;
        req.permSetName2 = permSets[1].Name;

        Test.startTest();
        List<ComparePermissionSetsAction.Response> responses = ComparePermissionSetsAction.runAction(
            new List<ComparePermissionSetsAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('differences'));
    }

    @isTest
    static void testCompareNonExistentPermSet() {
        ComparePermissionSetsAction.Request req = new ComparePermissionSetsAction.Request();
        req.permSetName1 = 'PermSetThatDoesNotExist_XYZ123';
        req.permSetName2 = 'AnotherFakePermSet_ABC456';

        Test.startTest();
        List<ComparePermissionSetsAction.Response> responses = ComparePermissionSetsAction.runAction(
            new List<ComparePermissionSetsAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
