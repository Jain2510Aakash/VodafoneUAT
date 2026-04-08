@istest
public class CheckProductMsAvaBatchTest {
public static void createTestData() {
        String gsRecordTypeID = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
    	Product2 testProduct = new Product2(
            Name = 'Test Product12',
            Family = 'OnlineService',
            Term_Duration__c = 'P1M',
            ProductCode = 'CFQ7TTC0MFT1',
            Product_Unique_Code__c = 'CFQ7TTC0MFT1:435ff6bcu',
            RecordTypeId = gsRecordTypeID,
            SKU_ID__c = '435ff6bcu'
        );
        insert testProduct;
    Apex_class_setting__c acs = new Apex_class_setting__c();
    acs.Email__c = 'aakash.jain@girikon.com';
    acs.Name = 'Email';
    insert acs;
    
    }
    @isTest
    static void testBatchExecution() {
        createTestData();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator2());
        Test.startTest();
        CheckProductMsAvaBatch batch = new CheckProductMsAvaBatch('Access token');
         ID batchJobId = Database.executeBatch(batch,5);
        Test.stopTest();
    }
     @isTest
    static void testBatchExecution1() {
         createTestData();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator2());
        Test.startTest();
         CheckProductMsAvaBatch batch = new CheckProductMsAvaBatch('Access token');
        ID batchJobId = Database.executeBatch(batch,5);
        Test.stopTest();
    }
    public class MockHttpResponseGenerator2 implements HttpCalloutMock {
        Public Integer statusCode;
        public MockHttpResponseGenerator2(){
            this.statusCode = 200;
        }
        public MockHttpResponseGenerator2(Integer statusCode){
            this.statusCode = statusCode;
        }
        public HttpResponse respond(HttpRequest req) {
            // Create a mock response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            
            List<String> supportedBilling  = new List<String>();
            supportedBilling.add('Monthly');
            supportedBilling.add('Annual');
            ProductAvaibilitesWrapper wrapperData = new ProductAvaibilitesWrapper();
            wrapperData.totalCount = 18;
            ProductAvaibilitesWrapper.sku sku = new ProductAvaibilitesWrapper.sku();
            sku.supportedBillingCycles = supportedBilling;
            ProductAvaibilitesWrapper.Terms terms1 = new ProductAvaibilitesWrapper.Terms();
            terms1.id = '67ygcts7b8';
            terms1.billingCycle = 'Monthly';
            terms1.description = 'for Test class';
            ProductAvaibilitesWrapper.Terms terms2 = new ProductAvaibilitesWrapper.Terms();
            terms2.id = '67ygcts7b8';
            //terms2.billingCycle = 'india';
            terms2.description = 'for Test class';
            ProductAvaibilitesWrapper.Terms terms5 = new ProductAvaibilitesWrapper.Terms();
            terms5.id = '67ygcts7b8';
            terms5.billingCycle = 'Annual';
            terms5.duration = 'one';
            terms5.description = 'for Test class';
            ProductAvaibilitesWrapper.Terms terms3 = new ProductAvaibilitesWrapper.Terms();
            terms3.id = '67ygct658s7rrb8';
            terms3.billingCycle = ' ';
            terms3.description = 'for Test class';           
            List<ProductAvaibilitesWrapper.Terms> termList1 = new List<ProductAvaibilitesWrapper.Terms>{terms3};
               
            List<ProductAvaibilitesWrapper.Terms> termList = new List<ProductAvaibilitesWrapper.Terms>{terms1,terms2,terms5};
                ProductAvaibilitesWrapper.Items item1 = new ProductAvaibilitesWrapper.Items();
            item1.id = '64ccd984-a014-4fa0-b5e6-7f9a952ffd9e';
            item1.productId = 'CFQ7TTC0MFT1';
            item1.skuId = '435ff6bcu';
            item1.terms = termList;
            item1.isPurchasable = true;
			item1.sku = sku;
            item1.isRenewable = false;
            
            
            ProductAvaibilitesWrapper.Items item2 = new ProductAvaibilitesWrapper.Items();
            item2.id = '64ccd984-a014-4fa0-b5e6-7f9a952ffd9e';
            item2.productId = 'CFQ7TTC0MFT2';
            item2.skuId = '435ff6bcu';
            item2.terms = termList;
            item2.isPurchasable = true;
            item2.sku = sku;
            item2.isRenewable = false;

            ProductAvaibilitesWrapper.Items item4 = new ProductAvaibilitesWrapper.Items();
            item4.id = '64ccd984-a014-4fa0-b5e6-7f9a952ffd9e';
            item4.productId = 'CFQ7TTC0MFT2';
            item4.isPurchasable = true;
            item4.skuId = '435ff6bcu';
            item4.terms = termList;
            item4.sku = sku; 
            item4.isRenewable = false;
            
            ProductAvaibilitesWrapper.Items item3 = new ProductAvaibilitesWrapper.Items();
            item3.id = '64ccd984-a014-4fa0-b5e6-7f9a952ffd934e';
            item3.productId = 'CFQ7TTC70MFT1';
            item3.skuId = '435f7f6bcu';
            item3.isPurchasable = true;
            item3.terms = termList1;
            item3.sku = sku;   
            item3.isRenewable = false;
            
            List<ProductAvaibilitesWrapper.Items> itemList = new List<ProductAvaibilitesWrapper.Items>{item1,item2,item3};
                wrapperData.items = itemList;
            String jsonData = JSON.serialize(wrapperData);
            System.debug('jsonData'+jsonData);
            res.setBody(jsonData);
            res.setStatusCode(this.statusCode);
            return res;
        }
    }
    
}