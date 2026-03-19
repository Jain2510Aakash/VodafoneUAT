@isTest
public class getCustomerBatchTest {
 public static void createTestData() {
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();

        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 4; i++) {
            Account acc = new Account(
                Name = 'TestAccount1 ' + i,
                RecordTypeId= gsRecordTypeID,
                Microsoft_ID__c = '64ccd984-a014-4fa0-b5e6-7f9a952ffd9e'
            );
            testAccounts.add(acc);
        }
         insert testAccounts;
 }
    static testMethod void testBatchExecution1() {
        createTestData();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator2());

        Test.startTest();
        getCustomerBatch batchJob = new getCustomerBatch();
        Database.executeBatch(batchJob);
        Test.stopTest();

        Integer accountCount = [SELECT COUNT() FROM Account];
        //System.assertEquals(5, accountCount, 'Expected 5 Accounts to be updated');
    }
     public class MockHttpResponseGenerator2 implements HttpCalloutMock {
         public HTTPResponse respond(HTTPRequest req) {
             HttpResponse res = new HttpResponse();
             if(req.getEndpoint() == 'https://api.partnercenter.microsoft.com/v1/customers') {
                 res.setHeader('Content-Type', 'application/json');
                 res.setStatusCode(200);
                 res.setBody('{"totalCount": 18, "items": [{"id": "64ccd984-a014-4fa0-b5e6-7f9a952ffd9A", "companyProfile": {"tenantId": "64ccd984-a014-4fa0-b5e6-7f9a952ffd9e", "domain": "sahilGriikon1237.onmicrosoft.com", "companyName": "Girikon Pvt", "links": {"self": {"uri": "/customers/64ccd984-a014-4fa0-b5e6-7f9a952ffd9e/profiles/company", "method": "GET", "headers": []}}, "attributes": {"objectType": "CustomerCompanyProfile"}}, "relationshipToPartner": "reseller", "links": {"self": {"uri": "/customers/64ccd984-a014-4fa0-b5e6-7f9a952ffd9e", "method": "GET", "headers": []}}, "attributes": {"objectType": "Customer"}}], "links": {"self": {"uri": "/customers", "method": "GET", "headers": []}}, "attributes": {"objectType": "Collection"}}');
             }
             else {
                 res.setHeader('Content-Type', 'application/json');
                 res.setStatusCode(200);
                 res.setBody('{	"id" : "64ccd984-a014-4fa0-b5e6-7f9a952ffd9e",	"billingProfile" : {		"defaultAddress" : {			"firstName":"Demo",			"lastName":"Test",			"phoneNumber":"0000000000",			"city":"Test city",			"country":"CC",		"postalCode":"000000",			"state":"Test State",			"addressLine1":"Test AddressLine1"		},		"email":"demo@test.com"	},"companyProfile":{"companyName":"Test Company"}}');
                 
             }
             return res;
         }
    }
}