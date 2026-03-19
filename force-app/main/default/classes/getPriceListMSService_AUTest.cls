@isTest
private class getPriceListMSService_AUTest {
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
        product1.Family = 'updatedlicensebased';
        product1.Product_Unique_Code_With_Duration__c = '78scb7dsyf8';
        insert product1;

        Id standardPricebookId = Test.getStandardPricebookId();
        PricebookEntry productPriceBook = new PricebookEntry();
        productPriceBook.Pricebook2Id = standardPricebookId;
        productPriceBook.Product2Id = product1.Id;
        productPriceBook.UnitPrice = 100;
        insert productPriceBook;
        
        Apex_class_setting__c updateCSVIndex = new Apex_class_setting__c();
        updateCSVIndex.Name = 'getPriceListMSService_AU';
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
    static void testGetPriceListMSService() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        getPriceListMSService_AU classname = new getPriceListMSService_AU('YOUR_ACCESS_TOKEN');
       // getPriceListMSService_AU service = new getPriceListMSService_AU('YOUR_ACCESS_TOKEN');
        //System.enqueueJob(service);
        Test.stopTest();
    }

    private class YourMockHttpResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            if(req.getEndPoint().contains('https://api.partner.microsoft.com/v1.0/sales/pricesheets(Market=')) {
                res.setStatusCode(200);
                res.setBody('\"ProductTitle\",\"ProductId\",\"SkuId\",\"SkuTitle\",\"Publisher\",\"SkuDescription\",\"UnitOfMeasure\",\"TermDuration\",\"BillingPlan\",\"Market\",\"Currency\",\"UnitPrice\",\"PricingTierRangeMin\",\"PricingTierRangeMax\",\"EffectiveStartDate\",\"EffectiveEndDate\",\"Tags\",\"ERP Price\",\"Segment\"\r\n\"10-year audit log retention\",\"CFQ7TTC0HL8Z\",\"0001\",\"10-Year Audit Log Retention Add On\",\"Microsoft Corporation\",\"To help meet more rigorous regulatory and internal compliance obligations or support longer running investigations, organizations can now add 10-year audit log retention to Advanced Audit. Once enabled, you can access the logs in the Microsoft 365 Compliance Center or through the Office 365 Management Activity API.\",\"\",\"P1M\",\"Monthly\",\"PG\",\"AUD\",\"2.88\",\"\",\"\",\"2024-02-01T00:00:00.0000000Z\",\"2024-03-13T23:14:50.8284786Z\",\"License\",\"3.6\",\"Commercial\"\r\n\"10-year audit log retention\",\"CFQ7TTC0HL8Z\",\"0001\",\"10-Year Audit Log Retention Add On\",\"Microsoft Corporation\",\"To help meet more rigorous regulatory and internal compliance obligations or support longer running investigations, organizations can now add 10-year audit log retention to Advanced Audit. Once enabled, you can access the logs in the Microsoft 365 Compliance Center or through the Office 365 Management Activity API.\",\"\",\"P1Y\",\"Annual\",\"PG\",\"AUD\",\"28.8\",\"\",\"\",\"2024-02-01T00:00:00.0000000Z\",\"2024-03-13T23:14:50.8284786Z\",\"License\",\"36\",\"Commercial\"\r\n');
            }
            else {
                res.setStatusCode(200);
                res.setBody('{"access_token": "your_mocked_access_token"}');
            }
            return res;
        }
    }
     @IsTest
    static void testExecuteMethod() {
        // Mocking the access token
        Test.setMock(HttpCalloutMock.class, new YourMockHttpResponse());
        String mockAccessToken = 'mock_access_token';
         Miscrosoft_Subscription__c ms  =  new Miscrosoft_Subscription__c();
        ms.Name='Batch Completion Check' ;
        insert ms;
        Test.startTest();
        getPriceListMSService_AU service = new getPriceListMSService_AU(mockAccessToken);
        System.enqueueJob(service);
        Test.stopTest();

        
    }
    @IsTest
    static void testBlobToString() {
        Blob testData = Blob.valueOf('Test String');
        String charset = 'UTF-8'; // Change this based on your requirements

        // Convert Blob to String
        //getPriceListMSService_AU.blobToString(testData, charset);

        
    }
    @IsTest
    static void testSafeSplit() {
        String inputString = 'apple,orange,banana,grape';
        String delimiter = ','; 

      
       //getPriceListMSService_AU.safeSplit(inputString, delimiter);

       
    }
}