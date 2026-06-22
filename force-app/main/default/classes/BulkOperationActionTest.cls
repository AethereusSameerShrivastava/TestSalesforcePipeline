@isTest
private class BulkOperationActionTest {

    @isTest
    static void testInsertAccounts() {
        String recordsJson = JSON.serialize(new List<Map<String, Object>>{
            new Map<String, Object>{ 'Name' => 'Bulk Insert Account 1' },
            new Map<String, Object>{ 'Name' => 'Bulk Insert Account 2' }
        });

        BulkOperationAction.Request req = new BulkOperationAction.Request();
        req.operation  = 'insert';
        req.objectName = 'Account';
        req.recordsJson = recordsJson;

        Test.startTest();
        List<BulkOperationAction.Response> responses = BulkOperationAction.runAction(
            new List<BulkOperationAction.Request>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, responses.size());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
        System.assertEquals(2, (Integer) result.get('processedCount'));
    }

    @isTest
    static void testUpdateAccounts() {
        Account acc = new Account(Name = 'Bulk Update Source');
        insert acc;

        String recordsJson = JSON.serialize(new List<Map<String, Object>>{
            new Map<String, Object>{ 'Id' => acc.Id, 'Name' => 'Bulk Updated Account' }
        });

        BulkOperationAction.Request req = new BulkOperationAction.Request();
        req.operation  = 'update';
        req.objectName = 'Account';
        req.recordsJson = recordsJson;

        Test.startTest();
        List<BulkOperationAction.Response> responses = BulkOperationAction.runAction(
            new List<BulkOperationAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testDeleteAccounts() {
        Account acc = new Account(Name = 'Bulk Delete Target');
        insert acc;

        String recordsJson = JSON.serialize(new List<Map<String, Object>>{
            new Map<String, Object>{ 'Id' => acc.Id }
        });

        BulkOperationAction.Request req = new BulkOperationAction.Request();
        req.operation  = 'delete';
        req.objectName = 'Account';
        req.recordsJson = recordsJson;

        Test.startTest();
        List<BulkOperationAction.Response> responses = BulkOperationAction.runAction(
            new List<BulkOperationAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(true, result.get('success'));
    }

    @isTest
    static void testInvalidOperation() {
        BulkOperationAction.Request req = new BulkOperationAction.Request();
        req.operation  = 'invalid_op';
        req.objectName = 'Account';
        req.recordsJson = '[]';

        Test.startTest();
        List<BulkOperationAction.Response> responses = BulkOperationAction.runAction(
            new List<BulkOperationAction.Request>{ req }
        );
        Test.stopTest();

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(responses[0].result);
        System.assertEquals(false, result.get('success'));
    }
}
