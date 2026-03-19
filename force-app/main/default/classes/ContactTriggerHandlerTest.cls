@isTest
public class ContactTriggerHandlerTest {
    public static string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
    @isTest
    static void testUpdateSyncStatusMS() {                
        // Create test Account
        Test.setMock(HttpCalloutMock.class, new ContactTriggerHandlerMock());
        
        Schema.SObjectType objType = Account.sObjectType;
        
        Map<String, Schema.RecordTypeInfo> rtMapByName = objType.getDescribe().getRecordTypeInfosByName();
        
        Schema.RecordTypeInfo rtInfo  = rtMapByName.get('MS Customer');
        
        String recordTypeId = rtInfo.getRecordTypeId();
        
        Account testAccount = new Account(
            
            Name = 'Test Account',
            
            SubscriptionId__c = 'TestSubscriptionId',
            
            Industry = 'Tourism & Trade',
            
            RecordTypeId = recordTypeId
            
        );
        
        insert testAccount;
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        // Create test Contact with MS Customer Record Type
        Contact testContact = new Contact(FirstName='Test',IsTriggerRunning__c=true, LastName='Contact', Email='test@example.com', AccountId=testAccount.Id,RecordTypeId=gsRecordTypeID);
        insert testContact;
        
        // Call the updateSyncStatusMS method
        ContactTriggerHandler.updateSyncStatusMS(new List<Contact>{testContact});
        
        // Retrieve the updated Contact from the database
        Contact updatedContact = [SELECT MS_Sync_Status__c FROM Contact WHERE Id=:testContact.Id LIMIT 1];
        
        
    }
    
    @isTest
    static void testOnAfterInsert() {
        // Create a RecordType for Contact
        
        
        // Create test Account
        
        
        Schema.SObjectType objType = Account.sObjectType;
        
        Map<String, Schema.RecordTypeInfo> rtMapByName = objType.getDescribe().getRecordTypeInfosByName();
        
        Schema.RecordTypeInfo rtInfo  = rtMapByName.get('MS Customer');
        
        String recordTypeId = rtInfo.getRecordTypeId();
        
        Account testAccount = new Account(
            
            Name = 'Test Account',
            
            SubscriptionId__c = 'TestSubscriptionId',
            
            Industry = 'Tourism & Trade',
            
            RecordTypeId = recordTypeId
            
        );
        
        insert testAccount;
        Test.setMock(HttpCalloutMock.class, new ContactTriggerHandlerMock());
        
        // Create test Contact with MS Customer Record Type
        Contact testContact = new Contact(FirstName='Test',RecordTypeId = gsRecordTypeID , LastName='Contact', Email='test@example.com', AccountId=testAccount.Id);
        insert testContact;
        
        // Call the onAfterInsert method
        Test.startTest();
        ContactTriggerHandler.onAfterInsert(new List<Contact>{testContact});
        Test.stopTest();
        
        
    }
    @isTest
    static void testCreateCustomer() {
        // Create test data
        Schema.SObjectType objType = Account.sObjectType;
        Map<String, Schema.RecordTypeInfo> rtMapByName = objType.getDescribe().getRecordTypeInfosByName();
        
        Schema.RecordTypeInfo rtInfo  = rtMapByName.get('MS Customer');
        
        String recordTypeId = rtInfo.getRecordTypeId();
        
        Account testAccount = new Account(
            
            Name = 'Test Account',
            
            SubscriptionId__c = 'TestSubscriptionId',
            
            Industry = 'Tourism & Trade',
            
            RecordTypeId = recordTypeId
            
        );
        
        insert testAccount;
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        // Create test Contact with MS Customer Record Type
        Contact testContact = new Contact(FirstName='Test', LastName='Contact', Email='test@example.com', AccountId=testAccount.Id,RecordTypeId=gsRecordTypeID);
        insert testContact;
        
        
        String body = '{"CompanyProfile": {"Domain": "test-domain.onmicrosoft.com"}, "billingProfile": {"email": "test@example.com", "culture": "en-AU", "language": "en", "companyName": "Test Company", "defaultAddress": {"country": "AU", "region": "TestRegion", "city": "TestCity", "state": "TestState", "addressLine1": "TestAddress", "postalCode": "1234", "firstName": "TestFirstName", "lastName": "TestLastName", "phoneNumber": "1234567890"}}}';
        String wrapAgreeJSON = '{"templateId": "test-template-id", "dateAgreed": "2023-01-01", "type": "TestAgreement", "primaryContact": {"email": "test@example.com", "firstName": "Test", "lastName": "Contact", "phoneNumber": "1234567890"}}';
        
        // Set up mock callout response
        Test.setMock(HttpCalloutMock.class, new ContactTriggerHandlerMock());
        
        // Call the createCustomer method
        Test.startTest();
        ContactTriggerHandler.createCustomer(body, testAccount.Id, wrapAgreeJSON);
        Test.stopTest();
        
        
    }
    
    
    @isTest
    static void testUpdateBillingProfile() {        
        // Create test data: Accounts, Contacts, and oldConMap, newConMap
        Schema.SObjectType objType = Account.sObjectType;
        Map<String, Schema.RecordTypeInfo> rtMapByName = objType.getDescribe().getRecordTypeInfosByName();
        Schema.RecordTypeInfo rtInfo  = rtMapByName.get('MS Customer');
        String recordTypeId = rtInfo.getRecordTypeId();
        Account testAccount = new Account(
            Name = 'Test Account',
            SubscriptionId__c = 'TestSubscriptionId',
            Industry = 'Tourism & Trade',
            RecordTypeId = recordTypeId
            
        );
        
        insert testAccount;
        
        Contact oldContact = new Contact(
            FirstName = 'Old First Name',
            LastName = 'Old Last Name',
            Email = 'old@example.com',
            MailingCity = 'Old City',
            MailingCountry = 'India',
            MailingPostalCode = '12345',
            MailingState = 'Rajasthan',
            MailingStreet = 'Old Street',
            MobilePhone = '1234567890',
            AccountId = testAccount.Id,
            recordTypeId = gsRecordTypeID,
            IsTriggerRunning__c = true
        );
        insert oldContact;
        
        Map<Id, Contact> oldConMap = new Map<Id, Contact>{oldContact.Id => oldContact};
            
            oldContact.FirstName = 'New First Name';
        oldContact.LastName = 'New Last Name';
        oldContact.Email = 'new@example.com';
        oldContact.MailingCity = 'New City';
        oldContact.MailingCountry = 'India';
        oldContact.MailingPostalCode = '54321';
        oldContact.MailingState = 'Rajasthan';
        oldContact.MailingStreet = 'New Street';
        oldContact.MobilePhone = '9876543210';
        oldContact.AccountId = testAccount.Id;
        oldContact.recordtypeId = gsRecordTypeId;
        oldContact.IsTriggerRunning__c = true;
        update oldContact;
        
        Map<Id, Contact> newConMap = new Map<Id, Contact>{oldContact.Id => oldContact};
            
            Test.setMock(HttpCalloutMock.class, new ContactTriggerHandlerMock());
        
        ContactTriggerHandler.updateBilllingProfile(oldConMap, newConMap);
        
        
        
    }
    
    
    
    @isTest
    static void testUpdateCustomer() {
        // Create a test contact and related account
        Schema.SObjectType objType = Account.sObjectType;
        Map<String, Schema.RecordTypeInfo> rtMapByName = objType.getDescribe().getRecordTypeInfosByName();
        Schema.RecordTypeInfo rtInfo  = rtMapByName.get('MS Customer');
        String recordTypeId = rtInfo.getRecordTypeId();
        Account acc = new Account(
            Name = 'Test Account',
            SubscriptionId__c = 'TestSubscriptionId',
            Industry = 'Tourism & Trade',
            RecordTypeId = recordTypeId
            
        );
        
        insert acc;
        Contact con = new Contact(
            FirstName = 'Test First Name',
            LastName = 'Test Last Name',
            Email = 'test@example.com',
            MailingCity = 'Test City',
            MailingCountry = 'India',
            MailingPostalCode = '12345',
            MailingState = 'Rajasthan',
            MailingStreet = 'Test Street',
            MobilePhone = '1234567890',
            AccountId = acc.Id,
            recordTypeId = gsRecordTypeID,
            IsTriggerRunning__c = true
        );
        insert con;
        
        // Set up mock callout response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        // Call the method to be tested
        Test.startTest();
        ContactTriggerHandler.updateCustomer(new Map<String, String>{'mockCustomerId' => acc.Id}, new Set<String>{con.Id});
        Test.stopTest();
        
        // Perform assertions based on the expected behavior after the callout
        Contact updatedContact = [SELECT Id, MS_Sync_Status__c FROM Contact WHERE Id = :con.Id LIMIT 1];
        System.assertEquals('MS Sync Completed', updatedContact.MS_Sync_Status__c);
    }
    
    // Mock HTTP response generator class
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a mock HTTP response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{"id": "mockCustomerId", "BillingProfile": {"id": "mockBillingProfileId", "attributes": {"etag": "mockEtag"}}}');
            return res;
        }
    }
    
}