/*
Created By          : Girikon (Mohd Sahil)
Created On          : Nov 25, 2023
@description        : This test class covered createCustomerMS.

Modification log --
Modified By         : 
Modified On         : 
@descrption         : 
*/

@isTest
public class createCustomerMSTest {
   /* @isTest
    static void testCreateCustomer() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        String requestBody ='{"CompanyProfile": {"Domain": "Vooegapigirikon26.onmicrosoft.com"},"billingProfile": {"email": "rohit.dua@informa.com","culture": "en-AU","language": "en","companyName": "Girikon","defaultAddress": {"country": "AU","region": "delhi","city": "delhi","state": "delhi","addressLine1": "ROhini","postalCode": "1234","firstName": "rohit1","lastName": "duaapihit","phoneNumber": "8588007709"}}}';
        String parentId = 'Test'; 
        String result = createCustomerMS.createCustomer(requestBody, parentId);
        System.assertEquals('success', result);
    }*/
    
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(201);
            String jsonResponse = '{"id":"8dc30d00-6320-4274-a784-95eb23bef4ca","commerceId":"861fd0bf-145a-41c2-ab66-29ddbaefccb7","companyProfile":{"tenantId":"8dc30d00-6320-4274-a784-95eb23bef4ca","domain":"Vodafonepngapitestgirikon.onmicrosoft.com","companyName":"Girikon"},"billingProfile":{"id":"PWJ4-DK73-BG7-AJ4D-SGB","email":"rohit.dua@informa.com","culture":"en-AU","language":"en","companyName":"Girikon","defaultAddress":{"country":"AU","region":"delhi","city":"delhi","state":"delhi","addressLine1":"ROhini","postalCode":"1234","firstName":"rohit1","lastName":"duaapihit","phoneNumber":"8588007709"}},"relationshipToPartner":"reseller","tags":[],"links":{"self":{"uri":"/customers/8dc30d00-6320-4274-a784-95eb23bef4ca","method":"GET","headers":[]}},"attributes":{"objectType":"Customer"}}';
            res.setBody(jsonResponse);
            return res;
        }
    }
    
    @isTest
    public static void test1() 
    {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
          String accountResellerRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();
          String accountRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
          String contactRecordTypeID = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
       // List<Contact> conList=new List<Contact>();
        Account a=new Account();
        a.Name = 'Test Reseller';
        a.RecordTypeId = accountResellerRecordTypeID;
        insert a;
        
        Contact portalContact = new contact(
            FirstName = 'test1',
            LastName = 'test2',
            Email = 'test1@gmail.com',
            RecordTypeId = contactRecordTypeID,
            AccountId = a.Id,
            MailingCity = 'test',
            MailingPostalCode = '2021',
            MailingState = 'Victoria',
            MailingCountry = 'Australia');
        insert portalContact;
      
        
		/* Query Community User Profile */
        Id profileId = [Select Id From Profile Where Name ='Vodafone Reseller User'].Id;
       String orgId = UserInfo.getOrganizationId();  
        String dateString =   
        String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');  
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));  
        String uniqueName = orgId + dateString + randomInt;  
        User tempUser = new User(  
            FirstName = 'test',  
            LastName = 'lastName',  
            email = uniqueName + '@sfdc' + orgId + '.org',  
            Username = uniqueName + '@sfdc' + orgId + '.org',  
            EmailEncodingKey = 'ISO-8859-1',  
            Alias = uniqueName.substring(18, 23),  
            TimeZoneSidKey = 'America/Los_Angeles',  
            LocaleSidKey = 'en_US',  
            LanguageLocaleKey = 'en_US',  
            ProfileId = profileId
        );   
        
        tempUser.ContactId =portalContact.Id;
       // tempUser.AccountId = a.Id;

        insert tempUser;
        
        
        
        
        Account acc=new Account();
        acc.ParentId = a.Id;
        acc.Name = 'Test Customer';
        acc.Domain__c = 'Micro@onmicrosoft.com';
        acc.RecordTypeId = accountRecordTypeID;
        insert acc;
        
        Contact con = new Contact();
       // con.AccountId = acc.Id;
        con.LastName = 'Test Customer';
        con.MobilePhone = '8671367132';
        con.Email = 'test@gmail.com';
        con.RecordTypeId = contactRecordTypeID;
        con.MailingCity = 'test';
        con.MailingPostalCode = '2021';
        con.MailingState = 'Victoria';
        con.MailingCountryCode = 'AU';
        
        //insert con;
        
         // Create an instance of the wrapper class
        createCustomerMS.AccountWrapper testWrapper = new createCustomerMS.AccountWrapper();
        testWrapper.Name = 'Test Wrapper';
        testWrapper.Domain = 'testdomain.com';
        testWrapper.BillingStreet = '123 Test Street';
        testWrapper.BillingCity = 'Test City';
        testWrapper.BillingState = 'VIC';
        testWrapper.BillingPostalCode = '1235';
        testWrapper.BillingCountry = 'AU';
        testWrapper.Contact = con;

        // Call the createNewCustomer method
        String result = createCustomerMS.createNewCustomer(JSON.serialize(testWrapper), tempUser.Id);

        // Assert the result
      //  System.assertEquals('Success', result, 'The result should be Success');
        
    }
}