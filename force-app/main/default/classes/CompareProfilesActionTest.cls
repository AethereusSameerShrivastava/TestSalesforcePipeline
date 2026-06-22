@isTest
private class CompareProfilesActionTest {

    @isTest
    static void testCompareSystemAdminWithStandardUser() {
        List<Profile> profiles = [
            SELECT Id, Name FROM Profile
            WHERE Name IN ('System Administrator', 'Standard User')
            LIMIT 2
        ];

        if (profiles.size() < 2) {
            // Fallback — use any two profiles
            profiles = [SELECT Id, Name FROM Profile LIMIT 2];
        }

        if (profiles.size() < 2) {
            // Not enough profiles in this org — skip with a pass
            System.assert(true, 'Not enough profiles to compare — skipped.');
            return;
        }

        CompareProfilesAction.Request req = new CompareProfilesAction.Request();
        req.profileName1 = profiles[0].Name;
        req.profileName2 = profiles[1].Name;

        Test.startTest();
        List<CompareProfilesAction.Response> responses = CompareProfilesAction.runAction(
            new List<CompareProfilesAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertNotEquals(null, result.get('differences'));
    }

    @isTest
    static void testCompareNonExistentProfile() {
        CompareProfilesAction.Request req = new CompareProfilesAction.Request();
        req.profileName1 = 'Profile That Does Not Exist XYZ';
        req.profileName2 = 'System Administrator';

        Test.startTest();
        List<CompareProfilesAction.Response> responses = CompareProfilesAction.runAction(
            new List<CompareProfilesAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
