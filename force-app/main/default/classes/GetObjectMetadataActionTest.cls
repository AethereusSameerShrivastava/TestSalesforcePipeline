@isTest
private class GetObjectMetadataActionTest {

    @isTest
    static void testGetAccountMetadata() {
        GetObjectMetadataAction.Request req = new GetObjectMetadataAction.Request();
        req.objectName = 'Account';

        Test.startTest();
        List<GetObjectMetadataAction.Response> responses = GetObjectMetadataAction.runAction(
            new List<GetObjectMetadataAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertEquals('Account', result.get('objectName'));
        System.assertNotEquals(null, result.get('fields'));
    }

    @isTest
    static void testGetContactMetadata() {
        GetObjectMetadataAction.Request req = new GetObjectMetadataAction.Request();
        req.objectName = 'Contact';

        Test.startTest();
        List<GetObjectMetadataAction.Response> responses = GetObjectMetadataAction.runAction(
            new List<GetObjectMetadataAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testInvalidObject() {
        GetObjectMetadataAction.Request req = new GetObjectMetadataAction.Request();
        req.objectName = 'NonExistentObject__xyz';

        Test.startTest();
        List<GetObjectMetadataAction.Response> responses = GetObjectMetadataAction.runAction(
            new List<GetObjectMetadataAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
