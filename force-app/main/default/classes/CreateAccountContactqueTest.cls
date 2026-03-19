@isTest
public class CreateAccountContactqueTest {

    @testSetup
    static void setupTestData() {
        String gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        String ContactRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();

        Account testAccount = new Account(
            Name = 'Existing Account 123',
            SubscriptionId__c = 'TestSubscriptionId',
            Industry = 'ICT',
            Domain__c = 'existing.com',
            Microsoft_ID__c = 'existingID',
            RecordTypeId = gsRecordTypeID
        );
        insert testAccount;

        /*Contact testContact = new Contact();
        testContact.AccountId = testAccount.Id;
        testContact.FirstName = 'Test';
        testContact.LastName = 'Contact';
        testContact.RecordTypeId = ContactRecordTypeID;
        insert testContact; */
    }

    @isTest
    static void testQueueableClass() {
        Test.setMock(HttpCalloutMock.class, new YourHttpCalloutMock());
                String gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();

 Account testAccount = new Account(
            Name = 'Existing Account 123',
            SubscriptionId__c = 'TestSubscriptionId',
            Industry = 'ICT',
            Domain__c = 'existing1.com',
            Microsoft_ID__c = 'existingID',
            RecordTypeId = gsRecordTypeID
        );
        insert testAccount;
        Test.startTest();
        List<Account> testAccounts = [SELECT Id,Domain__c FROM Account WHERE Domain__c = 'existing.com' limit 1];
        system.debug('testAccounts' + testAccounts);
        CreateAccountContactque queueableInstance = new CreateAccountContactque(testAccounts, 'your_access_token');
        System.enqueueJob(queueableInstance);

        Test.stopTest();
        List<Contact> createdContacts = [SELECT Id FROM Contact];
        ///System.assertEquals(1, createdContacts.size(), 'Expected one Contact to be created');

        List<Account> updatedAccounts = [SELECT Id FROM Account WHERE Name = 'Existing Account 123'];
        //System.assertEquals(1, updatedAccounts.size(), 'Expected one Account to be updated');
    }

    public class YourHttpCalloutMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setHeader('Content-Type', 'application/json');
            response.setStatusCode(200);
             createAccountContactWrap cls = new createAccountContactWrap();
            cls.id = '4ae00c63-3be1-4f18-b9fd-7978c62b484f';
            cls.commerceId = '8d06967b-b69f-4037-a10b-2c42d5efcf8e';
            cls.relationshipToPartner = 'reseller';

            createAccountContactWrap.cls_companyProfile companyProfile = new createAccountContactWrap.cls_companyProfile();
            companyProfile.tenantId = 'existingID';
            companyProfile.domain ='existing.com'; //''DM100523.onmicrosoft.com';
            companyProfile.companyName = 'Mohit traders Pvt ltd';
            cls.companyProfile = companyProfile;

            // Populate billingProfile
            createAccountContactWrap.cls_billingProfile billingProfile = new createAccountContactWrap.cls_billingProfile();
            billingProfile.id = 'ARHK-S4J6-BG7-AJ4D-SGB';
            billingProfile.email = 'mohit@gmail.com';
            billingProfile.culture = 'en-AU';
            billingProfile.language = 'en';
            billingProfile.companyName = 'Mohit traders Pvt ltd';

            // Populate defaultAddress
            createAccountContactWrap.cls_defaultAddress defaultAddress = new createAccountContactWrap.cls_defaultAddress();
            defaultAddress.country = 'AU';
            defaultAddress.region = 'UP';
            defaultAddress.city = 'Noida';
            defaultAddress.state = 'UP';
            defaultAddress.addressLine1 = 'ROhini';
            defaultAddress.postalCode = '1243';
            defaultAddress.firstName = 'Mohit';
            defaultAddress.lastName = 'Aggrawal';
            defaultAddress.phoneNumber = '12432143125';
            billingProfile.defaultAddress = defaultAddress;

            cls.billingProfile = billingProfile;
            String jsonString = JSON.serialize(cls);
            response.setBody(jsonString);
            return response;
        }
    }
}