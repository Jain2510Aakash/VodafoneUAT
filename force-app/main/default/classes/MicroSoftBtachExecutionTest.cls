@isTest
private class MicroSoftBtachExecutionTest {
	@testSetup
    public static void MicroSoftBtachExecutionTest(){
        // Create a custom setting record
        Miscrosoft_Subscription__c mSubs = new Miscrosoft_Subscription__c(
            Name = 'Batch Completion Check',
            Batch_Id__c = 'SomeBatchId'
        );
        insert mSubs;
    }
    // Mock class for the HttpCalloutMock interface
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            // Create a mock response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status": "success"}');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testRunBtachClasses() {
        
        // Set up a mock callout response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        // Call the runBtachClasses method with different batch class names
        MicroSoftBtachExecution.runBtachClasses('Sync Subscriptions');
        
        Test.stopTest();

        
    }
    
     @isTest
    static void testRunBtachClasses2() {
        
        // Set up a mock callout response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
       
        MicroSoftBtachExecution.runBtachClasses('Sync Online Services Products');
       
        Test.stopTest();

        // Add assertions if needed
    }
    
     @isTest
    static void testRunBtachClasses3() {
        
        // Set up a mock callout response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        
       MicroSoftBtachExecution.runBtachClasses('Sync Software Products');
        Test.stopTest();

        
    }
    
    
    

    @isTest
    static void testGetCustomeSettingFieldValue() {
        // Create a custom setting record
        Miscrosoft_Subscription__c mSubs = new Miscrosoft_Subscription__c(
            Name = 'Batch Completion Check',
            Batch_Id__c = 'SomeBatchId'
        );
        insert mSubs;
        List<AsyncApexJob> joId = [ SELECT Id,Status FROM AsyncApexJob WHERE  Status = 'Completed' OR Status = 'Failed'];
        

        // Set up a mock callout response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Call the getCustomeSettingFieldValue method
        Test.startTest();
        Boolean result = MicroSoftBtachExecution.getCustomeSettingFieldValue();
        Test.stopTest();

        // Add assertions based on the expected behavior of the method
        System.assert(result == null || result == false);
    }
    
    @isTest
    static void testExceptionHandling() {
        
        Miscrosoft_Subscription__c mSubs = new Miscrosoft_Subscription__c(
            Name = 'Batch Completion Check'
            
        );
        insert mSubs;
        
        Test.startTest();
        try {
            Boolean result = MicroSoftBtachExecution.getCustomeSettingFieldValue();
            
            System.assertEquals(null, result, 'Result should be null when Batch_Id__c is null');
        } catch (AuraHandledException e) {
            
            System.assertNotEquals(null, e.getMessage(), 'Exception message should not be null');
            
        }
        Test.stopTest();
    }
    
}