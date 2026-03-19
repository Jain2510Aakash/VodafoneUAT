@isTest
public class GetPriceListMS_AUTest {
    @testSetup
    static void setup() {
        Schema.SObjectType objType = Product2.sObjectType;
        Map<String, Schema.RecordTypeInfo> rtMapByName = objType.getDescribe().getRecordTypeInfosByName();
        Schema.RecordTypeInfo rtInfo = rtMapByName.get('Microsoft');
        String recordTypeId = rtInfo.getRecordTypeId();

        Product2 product1 = new Product2();
        product1.Name = 'test product 1';
        product1.RecordTypeId = recordTypeId;
        product1.Price_Type__c = 'Monthly';
        product1.Family = 'software';
        product1.Product_Unique_Code_With_Duration__c = '78scb7dsyf8';
        insert product1;

        Id standardPricebookId = Test.getStandardPricebookId();
        PricebookEntry productPriceBook = new PricebookEntry();
        productPriceBook.Pricebook2Id = standardPricebookId;
        productPriceBook.Product2Id = product1.Id;
        productPriceBook.UnitPrice = 100;
        insert productPriceBook;
        
        Apex_class_setting__c updateCSVIndex = new Apex_class_setting__c();
        updateCSVIndex.Name = 'GetPriceListMS_AU';
        updateCSVIndex.csvIndex__c = 0;
        INSERT updateCSVIndex;
        
        Apex_class_setting__c testingEmail = new Apex_class_setting__c();
        testingEmail.Name = 'Test Email';
        testingEmail.Email__c = 'test.User@girikon.com';
        INSERT testingEmail;
        
        Miscrosoft_Subscription__c mSubs = new Miscrosoft_Subscription__c();
        mSubs.name = 'Batch Completion Check';
        INSERT mSubs;
    }
    @isTest
    static void testQueueableExecution() {
        // Set up test data
        String gsRecordTypeID = Schema.getGlobalDescribe().get('Product2').getDescribe().getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();

        // Create a mock HTTP response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Start test execution
        Test.startTest();

        // Assuming you have an access token to pass to the constructor
        String accessToken = 'your_access_token';
        System.enqueueJob(new getPriceListMS_AU(accessToken));

        Test.stopTest();

        // Add assertions as needed
    }

    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'text/csv');
            res.setStatusCode(200);
            // Add your CSV response here
            String csvResponse = '\"ProductTitle\",\"ProductId\",\"SkuId\",\"SkuTitle\",\"Publisher\",\"SkuDescription\",\"UnitOfMeasure\",\"TermDuration\",\"BillingPlan\",\"Market\",\"Currency\",\"UnitPrice\",\"PricingTierRangeMin\",\"PricingTierRangeMax\",\"EffectiveStartDate\",\"EffectiveEndDate\",\"Tags\",\"ERP Price\",\"Segment\"\r\n\"10-year audit log retention\",\"CFQ7TTC0HL8Z\",\"0001\",\"10-Year Audit Log Retention Add On\",\"Microsoft Corporation\",\"To help meet more rigorous regulatory and internal compliance obligations or support longer running investigations, organizations can now add 10-year audit log retention to Advanced Audit. Once enabled, you can access the logs in the Microsoft 365 Compliance Center or through the Office 365 Management Activity API.\",\"\",\"P1M\",\"Monthly\",\"PG\",\"AUD\",\"2.88\",\"\",\"\",\"2024-02-01T00:00:00.0000000Z\",\"2024-03-13T23:14:50.8284786Z\",\"License\",\"3.6\",\"Commercial\"\r\n\"10-year audit log retention\",\"CFQ7TTC0HL8Z\",\"0001\",\"10-Year Audit Log Retention Add On\",\"Microsoft Corporation\",\"To help meet more rigorous regulatory and internal compliance obligations or support longer running investigations, organizations can now add 10-year audit log retention to Advanced Audit. Once enabled, you can access the logs in the Microsoft 365 Compliance Center or through the Office 365 Management Activity API.\",\"\",\"P1Y\",\"Annual\",\"PG\",\"AUD\",\"28.8\",\"\",\"\",\"2024-02-01T00:00:00.0000000Z\",\"2024-03-13T23:14:50.8284786Z\",\"License\",\"36\",\"Commercial\"\r\n';
            res.setBody(csvResponse);
            return res;
        }
    }
}