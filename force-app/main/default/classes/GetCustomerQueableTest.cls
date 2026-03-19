@isTest
public class GetCustomerQueableTest {
    static testMethod void testQueueableExecution() {
        // Set up test data
        String gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        Account testAccount = new Account(
            Name = 'Existing Account',
            SubscriptionId__c = 'TestSubscriptionId',
            Industry = 'ICT',
            Domain__c = 'DM100523.onmicrosoft.com',
            Microsoft_ID__c = 'existingID',
            RecordTypeId = gsRecordTypeID
        );
        insert testAccount;
        
         
        Test.startTest();
       Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.stopTest();
        // GetCustomerQueable queueableInstance = new GetCustomerQueable();
        //System.enqueueJob(queueableInstance);
         System.enqueueJob(new GetCustomerQueable());
        
        // Verify the results
        List<Account> accounts = [SELECT Id, Name, Domain__c, Microsoft_ID__c FROM Account];
        //System.assertEquals(3, accounts.size()); // Two from the mock response and one existing account
        
        
    }
    
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            //String jsonResponse = '{"totalCount":2,"items":[{"companyProfile":{"domain":"example1.com","tenantId":"abc123","companyName":"Example Company 1"}}},{"companyProfile":{"domain":"example2.com","tenantId":"xyz456","companyName":"Example Company 2"}}],"links":{"self":{"uri":"/customers","method":"GET","headers":[]}},"attributes":{"objectType":"customerCollection"}}';
            String jsonResponse ='{ "totalCount": 2, "items": [ { "companyProfile": { "domain": "example1.com", "tenantId": "abc123", "companyName": "Example Company 1" } }, { "companyProfile": { "domain": "example2.com", "tenantId": "xyz456", "companyName": "Example Company 2" } } ], "links": { "self": { "uri": "/customers", "method": "GET", "headers": [] } }, "attributes": { "objectType": "customerCollection" } }';
            res.setBody(jsonResponse);
            return res;
        }
    }
}