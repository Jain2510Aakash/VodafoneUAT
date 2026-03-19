@isTest
private class GetPriceListMSServiceTest {
    @testSetup
    public static void createTestSetup() {
        String gsRecordTypeID = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();        
        Product2 testProduct = new Product2(
            Name = 'Test Product121',
            Family = 'OnlineService',
            ProductCode = 'TEST123',
            Product_Unique_Code__c = '12345',
            RecordTypeId = gsRecordTypeID,
            SKU_ID__c = '006',
            Product_Unique_Code_With_Duration__c = '007'
        );
        insert testProduct;
        
        Apex_class_setting__c updateCSVIndex = new Apex_class_setting__c();
        updateCSVIndex.Name = 'GetPriceListMSService';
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
    static void testFetchAccessToken() {
        // Set up a test page reference
        PageReference pageRef = Page.MS_GetPriceBookToken; // Replace YourPageName with the actual name of your Visualforce page
        pageRef.getParameters().put('code', 'your_test_code');

        // Set up mock callouts
        Test.setMock(HttpCalloutMock.class, new YourMockHttpResponse());

        // Test the fetchAccessToken method
        Test.startTest();
        MS_PriceBookTokenController controller = new MS_PriceBookTokenController();
        controller.fetchAccessToken();
        Test.stopTest();

        // Add assertions based on your expected behavior
        // Example: System.assertEquals('expected_value', actual_value);
    }

    @isTest
    static void testGetAccessToken() {
        Token_Setting__c tokenSetting = new Token_Setting__c(
            Name = 'First_Load',
            Expires_IN__c = 3600,
            Expiry_DateTime__c = System.now().addSeconds(3600),
            Token__c = 'your_test_token'
        );
        insert tokenSetting;

        // Set up mock callouts
        Test.setMock(HttpCalloutMock.class, new YourMockHttpResponse());

        // Test the getAccessToken method
        Test.startTest();
        String accessToken = MS_PriceBookTokenController.getAccessToken();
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
}