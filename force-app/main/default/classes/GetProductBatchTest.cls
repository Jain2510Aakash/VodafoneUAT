@isTest
public class GetProductBatchTest {
    public static void createTestData() {
        String gsRecordTypeID = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();   
        Product2 testProduct = new Product2(
            Name = 'Test Product12',
            Family = 'software',
            Term_Duration__c = 'P1M',
            ProductCode = 'TEST123',
            Product_Unique_Code__c = '12345',
            RecordTypeId = gsRecordTypeID
        );
        insert testProduct;
    }
    @isTest
    static void testBatchExecution() {
        createTestData();
        Test.setMock(HttpCalloutMock.class, new GetProductMsHttpCalloutMock());
        Test.startTest();
        getProductBatch batch = new getProductBatch();
        ID batchJobId = Database.executeBatch(batch,5);
        Test.stopTest();
    }
     
}