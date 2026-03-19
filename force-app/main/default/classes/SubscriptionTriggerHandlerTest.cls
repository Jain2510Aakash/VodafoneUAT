@isTest
private class SubscriptionTriggerHandlerTest {
    @isTest
    static void testOnAfterInsert() {
        // Create test data
        Subscription__c testSubscription1 = new Subscription__c(
            Category__c = 'Service',
            CatalogItemId__c = 'MS-AZR-0145P',
            Quantity__c = 2,
            Billing_Frequency__c = 'Monthly',
            Term_Duration__c = '1 year'
        );

        Subscription__c testSubscription2 = new Subscription__c(
            Category__c = 'software',
            CatalogItemId__c = 'MS-AZR-0145P',
            Quantity__c = 1,
            Billing_Frequency__c = 'Quarterly'
        );

        List<Subscription__c> testSubscriptions = new List<Subscription__c>{testSubscription1, testSubscription2};

        // Call the handler method
        Test.startTest();
        String jsonResponse = SubscriptionTriggerHandler.onAfterInsert(testSubscriptions);
        Test.stopTest();

        // Verify the expected JSON response
        System.assertNotEquals(null, jsonResponse, 'JSON response should not be null');
        // Add more assertions as needed
        // ...
    }
}