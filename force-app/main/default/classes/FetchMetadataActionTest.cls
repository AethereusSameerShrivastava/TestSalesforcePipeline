@isTest
private class FetchMetadataActionTest {

    @isTest
    static void testFetchApexClassByName() {
        // Query an existing Apex class name to use in the test
        List<ApexClass> classes = [SELECT Name FROM ApexClass WHERE Name = 'FetchMetadataAction' LIMIT 1];

        FetchMetadataAction.Request req = new FetchMetadataAction.Request();
        req.metadataType = 'ApexClass';
        req.name         = classes.isEmpty() ? 'FetchMetadataAction' : classes[0].Name;

        Test.startTest();
        List<FetchMetadataAction.Response> responses = FetchMetadataAction.runAction(
            new List<FetchMetadataAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertNotEquals(null, result.get('success'));
    }

    @isTest
    static void testFetchNonExistentItem() {
        FetchMetadataAction.Request req = new FetchMetadataAction.Request();
        req.metadataType = 'ApexClass';
        req.name         = 'ThisClassDefinitelyDoesNotExist_xyz12345';

        Test.startTest();
        List<FetchMetadataAction.Response> responses = FetchMetadataAction.runAction(
            new List<FetchMetadataAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }

    @isTest
    static void testUnsupportedMetadataType() {
        FetchMetadataAction.Request req = new FetchMetadataAction.Request();
        req.metadataType = 'UnsupportedType';
        req.name         = 'SomeName';

        Test.startTest();
        List<FetchMetadataAction.Response> responses = FetchMetadataAction.runAction(
            new List<FetchMetadataAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
