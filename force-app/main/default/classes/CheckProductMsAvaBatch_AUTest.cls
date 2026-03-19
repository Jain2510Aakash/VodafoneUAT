@isTest
public class CheckProductMsAvaBatch_AUTest {   
    // Mock class for the HttpCalloutMock interface
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        Public Integer statusCode;
        public MockHttpResponseGenerator(){
            this.statusCode = 202;
        }
        public MockHttpResponseGenerator(Integer statusCode,string t){
            this.statusCode = statusCode;
        }

        public HttpResponse respond(HttpRequest req) {
            // Create a mock response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            
            List<String> supportedBilling  = new List<String>();
            supportedBilling.add('Monthly');
            supportedBilling.add('Annually');
            ProductAvaibilitesWrapper wrapperData = new ProductAvaibilitesWrapper();
            wrapperData.totalCount = 18;
            ProductAvaibilitesWrapper.sku sku = new ProductAvaibilitesWrapper.sku();
            sku.supportedBillingCycles = supportedBilling;
            ProductAvaibilitesWrapper.Terms terms1 = new ProductAvaibilitesWrapper.Terms();
            terms1.id = '67ygcts7b8';
            terms1.billingCycle = 'india';
            terms1.description = 'for Test class';
            ProductAvaibilitesWrapper.Terms terms2 = new ProductAvaibilitesWrapper.Terms();
            terms2.id = '67ygcts7b8';
            //terms2.billingCycle = 'india';
            terms2.description = 'for Test class';
            ProductAvaibilitesWrapper.Terms terms5 = new ProductAvaibilitesWrapper.Terms();
            terms5.id = '67ygcts7b8';
            terms5.billingCycle = 'india';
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
            
            
            ProductAvaibilitesWrapper.Items item2 = new ProductAvaibilitesWrapper.Items();
            item2.id = '64ccd984-a014-4fa0-b5e6-7f9a952ffd9e';
            item2.productId = 'CFQ7TTC0MFT2';
            item2.skuId = '435ff6bcu';
            item2.terms = termList;
            item2.isPurchasable = true;
            item2.sku = sku;

            ProductAvaibilitesWrapper.Items item4 = new ProductAvaibilitesWrapper.Items();
            item4.id = '64ccd984-a014-4fa0-b5e6-7f9a952ffd9e';
            item4.productId = 'CFQ7TTC0MFT2';
            item4.isPurchasable = true;
            item4.skuId = '435ff6bcu';
            item4.terms = termList;
            item4.sku = sku;            
            
            ProductAvaibilitesWrapper.Items item3 = new ProductAvaibilitesWrapper.Items();
            item3.id = '64ccd984-a014-4fa0-b5e6-7f9a952ffd934e';
            item3.productId = 'CFQ7TTC70MFT1';
            item3.skuId = '435f7f6bcu';
            item3.isPurchasable = true;
            item3.terms = termList1;
            item3.sku = sku;            
            
            List<ProductAvaibilitesWrapper.Items> itemList = new List<ProductAvaibilitesWrapper.Items>{item1,item2,item3};
                wrapperData.items = itemList;
            String jsonData = JSON.serialize(wrapperData);
            System.debug('jsonData'+jsonData);
            res.setBody(jsonData);
            res.setStatusCode(this.statusCode);
            return res;
        }
    }
    
    @testSetup
    static void setup() {
        Schema.SObjectType objType = Product2.sObjectType;
        Map<String, Schema.RecordTypeInfo> rtMapByName = objType.getDescribe().getRecordTypeInfosByName();
        Schema.RecordTypeInfo rtInfo  = rtMapByName.get('Microsoft');
        String recordTypeId = rtInfo.getRecordTypeId();
        
        Product2 product1 = new Product2();
        product1.Name = 'test product 1';
        product1.RecordTypeId = recordTypeId;
        product1.Price_Type__c = 'Monthly';
        product1.Family = 'service';
        product1.ProductCode = 'CFQ7TTC0MFT1';
        product1.SKU_ID__c = '435ff6bcu';
        product1.Product_Unique_Code__c = 'CFQ7TTC0MFT1:435ff6bcu:india:AU';
        product1.Billing_Type__c = 'Annual';
        insert product1;
        Product2 product2 = new Product2();
        product2.Name = 'test product 1';
        product2.RecordTypeId = recordTypeId;
        product2.Price_Type__c = 'Monthly';
        product2.Family = 'service';
        product2.ProductCode = 'CFQ7TTC0MFT2';
        product2.SKU_ID__c = '435ff6bcu';
        product2.Product_Unique_Code__c = 'CFQ7TTC0MFT2:435ff6bcu:india:AU';
        product2.Billing_Type__c = 'Annual';
        insert product2;
        /*Product2 product2 = new Product2();
product2.Name = 'test product 54656';
product2.RecordTypeId = recordTypeId;
product2.Price_Type__c = 'Monthly';
product2.Family = 'service';
product2.ProductCode = 'CFQ7TTC0MFT134';
product2.SKU_ID__c = '435ff6bcu';
product2.Product_Unique_Code__c = 'CFQ7TTC0MFT134:435ff6bcu:japan:AU';
product2.Billing_Type__c = 'Monthly';
insert product2;*/
        
        Id standardPricebookId = Test.getStandardPricebookId();
        PricebookEntry productPriceBook = new PricebookEntry();
        productPriceBook.Pricebook2Id = standardPricebookId;
        productPriceBook.Product2Id = product1.Id;
        productPriceBook.UnitPrice = 100;
        insert productPriceBook;
    }
    
    @isTest
    static void testBatchWithCallout() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
       /* CheckProductMsAvaBatch_AU batchInstance = new CheckProductMsAvaBatch_AU('testAccessToken');
        Database.executeBatch(batchInstance);*/
        Test.stopTest();
    } 
}