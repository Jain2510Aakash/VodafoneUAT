@isTest
public class GetProductMSTest {
     public static void createTestData() {
        String gsRecordTypeID = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
         Product2 testProduct = new Product2(
            Name = 'Test Product127',
            Family = 'service',
            Term_Duration__c = 'P1M',
            ProductCode = 'TEST123',
            Product_Unique_Code__c = '12345',
            RecordTypeId = gsRecordTypeID
        );
        insert testProduct;
    }
    @isTest
    static void testGetProducts() {
        
        Test.setMock(HttpCalloutMock.class, new GetProductMsHttpCalloutMock());
        Test.startTest();
        GetProductMS.getProducts();
        Test.stopTest();
        
       
    }
}