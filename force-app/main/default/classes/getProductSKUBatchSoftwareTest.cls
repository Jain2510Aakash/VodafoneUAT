@isTest
public class getProductSKUBatchSoftwareTest {
    public static void createTestData() {
        String gsRecordTypeID = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();        
        Product2 testProduct = new Product2(
            Name = 'Test Product121',
            Family = 'Software',
            ProductCode = 'TEST123',
            Product_Unique_Code__c = '12345',
            RecordTypeId = gsRecordTypeID
        );
        insert testProduct;
    }
    
    static testMethod void testBatchExecution1() {
        createTestData();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        Test.startTest();
        String access_token = 'your_access_token'; // Set the access token accordingly
        getProductSKUBatchSoftware batchJob = new getProductSKUBatchSoftware(access_token);
        Database.executeBatch(batchJob);
        Test.stopTest();
    }
    
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            String jsonResponse = '{"totalCount":2,"items":[{"id":"SKU123","productId":"PROD456","title":"Software Product 1","description":"Description of Product 1","minimumQuantity":1,"maximumQuantity":10,"isTrial":false,"supportedBillingCycles":["Monthly","Annual"],"purchasePrerequisites":["Prerequisite 1","Prerequisite 2"],"inventoryVariables":[],"provisioningVariables":[],"actions":["Action 1","Action 2"],"dynamicAttributes":{"isMicrosoftProduct":true,"licenseType":"Standard"},"links":{"self":{"uri":"/availability/SKU123","method":"GET","headers":[]}}},{"id":"SKU789","productId":"PROD101","title":"Software Product 2","description":"Description of Product 2","minimumQuantity":5,"maximumQuantity":20,"isTrial":true,"supportedBillingCycles":["Monthly"],"purchasePrerequisites":["Prerequisite 3"],"inventoryVariables":[],"provisioningVariables":[],"actions":["Action 3"],"dynamicAttributes":{"isMicrosoftProduct":false,"licenseType":"Enterprise"},"links":{"self":{"uri":"/availability/SKU789","method":"GET","headers":[]}}}],"links":{"availabilities":{"uri":"/availabilities","method":"GET","headers":[]},"self":{"uri":"/availabilities","method":"GET","headers":[]}},"attributes":{"objectType":"SoftwareProductSKUWrapper"}}';
            res.setBody(jsonResponse);
            return res;
        }
    }
}