@isTest
public class createCustomerBatchTest { 
    public static void createTestData() {
        
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();
        string  gsRecordTypeMSCustomerID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();

        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            Account acc = new Account(
                Name = 'Test Account77 ' + i,
                RecordTypeId= gsRecordTypeID,
                Microsoft_ID__c = '8dc30d00-6320-4274-a784-95eb23bef4ca'
            );
            testAccounts.add(acc);
        }
        insert testAccounts;

        List<Contact> testContacts = new List<Contact>();
        for (Integer i = 0; i < 5; i++) {
            Contact con = new Contact(
                accountId = testAccounts[i].Id,
                FirstName = 'Test First Name1 ' + i,
                LastName = 'Test Last Name2 ' + i,
                Email = 'testemail1' + i + '@example.com',
                RecordTypeId = gsRecordTypeMSCustomerID
            );
            testContacts.add(con);
        }
        insert testContacts;
    }

    static testMethod void testBatchExecution1() {
        
        createTestData();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator1());
list<account> alist1 =[select id from account ];
        list<string> alist =  new list<string>();
        for(account a : alist1){
            alist.add(a.id);
        }
        Test.startTest();
        createCustomerBatch batchJob = new createCustomerBatch('' + '1234567',alist);
        Database.executeBatch(batchJob);
        Test.stopTest();

        Integer contactCount = [SELECT COUNT() FROM Contact];
        Integer accountCount = [SELECT COUNT() FROM Account];
        system.debug('contactCount'+contactCount);
    }
     public class MockHttpResponseGenerator1 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            String jsonResponse = '{"id":"8dc30d00-6320-4274-a784-95eb23bef4ca","commerceId":"861fd0bf-145a-41c2-ab66-29ddbaefccb7","companyProfile":{"tenantId":"8dc30d00-6320-4274-a784-95eb23bef4ca","domain":"Vodafonepngapitestgirikon.onmicrosoft.com","companyName":"Girikon"},"billingProfile":{"id":"PWJ4-DK73-BG7-AJ4D-SGB","email":"rohit.dua@informa.com","culture":"en-AU","language":"en","companyName":"Girikon","defaultAddress":{"country":"India","region":"delhi","city":"delhi","state":"delhi","addressLine1":"ROhini","postalCode":"1234","firstName":"rohit1","lastName":"duaapihit","phoneNumber":"8588007709"}},"relationshipToPartner":"reseller","tags":[],"links":{"self":{"uri":"/customers/8dc30d00-6320-4274-a784-95eb23bef4ca","method":"GET","headers":[]}},"attributes":{"objectType":"Customer"}}';
            res.setBody(jsonResponse);
            return res;
        }
    }
}