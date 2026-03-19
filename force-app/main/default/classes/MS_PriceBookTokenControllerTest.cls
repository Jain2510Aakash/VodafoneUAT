@isTest
private class MS_PriceBookTokenControllerTest {

    @testSetup
    public static void createTestSetup() {
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User']; 
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com', 
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
                          LocaleSidKey='en_US', ProfileId = p.Id, 
                          TimeZoneSidKey='America/Los_Angeles', UserName='standarduser@testorg.com');

        Miscrosoft_Subscription__c mSubs = new Miscrosoft_Subscription__c();
        mSubs.name = 'Batch Completion Check';
        INSERT mSubs;
        
        Apex_class_setting__c testingEmail = new Apex_class_setting__c();
        testingEmail.Name = 'Test Email';
        testingEmail.Email__c = 'test.User@girikon.com';
        INSERT testingEmail;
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
    static void testFetchAccessToken1() {
        // Set up a test page reference
        PageReference pageRef = Page.MS_GetPriceBookToken; // Replace YourPageName with the actual name of your Visualforce page
        pageRef.getParameters().put('code', 'your_test_code');
        
        Apex_class_setting__c updateCSVIndex = new Apex_class_setting__c();
        updateCSVIndex.Name = 'getPriceListMS';
        updateCSVIndex.csvIndex__c = 15;
        INSERT updateCSVIndex;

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
    
    @isTest
    static void testGetAccessToken1() {
        Token_Setting__c tokenSetting = new Token_Setting__c(
            Name = 'First_Load',
            Expires_IN__c = 3600,
            Expiry_DateTime__c = System.now().addSeconds(3600),
            Token__c = 'your_test_token'
        );
        insert tokenSetting;

        Apex_class_setting__c updateCSVIndex = new Apex_class_setting__c();
        updateCSVIndex.Name = 'getPriceListMS';
        updateCSVIndex.csvIndex__c = 15;
        INSERT updateCSVIndex;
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
            res.setStatusCode(200);
            res.setBody('{"access_token": "your_mocked_access_token"}');
            return res;
        }
    }
}