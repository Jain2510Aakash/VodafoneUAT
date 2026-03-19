@isTest
public class GetSubscriptionLineItemBtachTest {
    
	
    static testMethod void testGetSubscriptionLineItemBtach(){
         String accountResellerRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();
        List<Subscription_Line_Item__c> subsList = new List<Subscription_Line_Item__c>();
        List<Subscription__c> subscriptionList = new List<Subscription__c>();
      	Account a=new Account();
        a.Name = 'Test Reseller';
        a.RecordTypeId = accountResellerRecordTypeID;
        insert a;
        
        Subscription__c sub=new Subscription__c();
        sub.Account__c = a.Id;
        //subscriptionList.add(sub);
        insert sub;
        
        Subscription_Line_Item__c subLine = new Subscription_Line_Item__c();
        subLine.Subscription__c = sub.Id;
        subLine.Account__c = a.Id;
        subLine.Name = 'Test Subs';
        subLine.Actual_Start_Date__c = System.today();
        
        subsList.add(subLine);
        
        if(!subsList.isEmpty())
        {
            Insert subsList;
        } 
        
        Test.startTest();
       Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.stopTest();
        
              // GetSubscriptionLineItemBtach batchClassInstance = new GetSubscriptionLineItemBtach(new List<Subscription__c>{sub});
        // Execute the batch
        //Database.executeBatch(batchClassInstance);

        
    }
    
     public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
           // res.getStatus('test');
            res.setStatus('Test');
            //String jsonResponse = '{"totalCount":2,"items":[{"companyProfile":{"domain":"example1.com","tenantId":"abc123","companyName":"Example Company 1"}}},{"companyProfile":{"domain":"example2.com","tenantId":"xyz456","companyName":"Example Company 2"}}],"links":{"self":{"uri":"/customers","method":"GET","headers":[]}},"attributes":{"objectType":"customerCollection"}}';
            //String jsonResponse ='{ "items": [ { "id": "SkU1234", "offerId": "PROD406", "offerName": "Software Product 1", "friendlyName": "Description of Product 1", "quantity": 1, "unitType": 10, "hasPurchasableAddons": false, "creationDate": "http://example.com/terms", "effectiveStartDate": "Monthly", "commitmentEndDate": "test", "commitmentEndDateTime": "acdsf" } ], "quantity": 5, "billingCycleEndDate": "2023-12-31", "effectiveStartDate": "2023-01-01", "billingCycle": "Monthly", "termDuration": "1 year", "Account__c": "AccountID123", "contact__c": "ContactID456", "Subscription__c": "SubscriptionID789" }';
            string jsonResponse = '{"id":"fbe1cb65-9e18-486c-c935-25dcf9c6ccaa","offerId":"DG7GMGF0L4TL:0003:DG7GMGF0DT7D","offerName":"Windows GGWA - Windows 11 Pro - Legalization Get Genuine","friendlyName":"Windows 11 GGWA","productType":{"id":"Software","displayName":"Software"},"quantity":1,"unitType":"Licenses","hasPurchasableAddons":false,"creationDate":"2024-01-23T09:19:29.0252671Z","effectiveStartDate":"2024-01-23T09:19:04.1752654Z","commitmentEndDate":"9999-12-31T23:59:59.9999999Z","cancellationAllowedUntilDate":"2024-02-22T09:19:40.6767491Z","status":"active","autoRenewEnabled":false,"isTrial":false,"billingType":"license","billingCycle":"one_time","termDuration":"","renewalTermDuration":"","isMicrosoftProduct":true,"partnerId":"","attentionNeeded":false,"actionTaken":false,"contractType":"subscription","links":{"product":{"uri":"/products/DG7GMGF0L4TL?country=AU","method":"GET","headers":[]},"sku":{"uri":"/products/DG7GMGF0L4TL/skus/0003?country=AU","method":"GET","headers":[]},"availability":{"uri":"/products/DG7GMGF0L4TL/skus/0003/availabilities/DG7GMGF0DT7D?country=AU","method":"GET","headers":[]},"self":{"uri":"/customers/5a0c5a85-b53e-45f3-826f-ad8b6cedb163/subscriptions/fbe1cb65-9e18-486c-c935-25dcf9c6ccaa","method":"GET","headers":[]}},"publisherName":"Microsoft","orderId":"74128817e340","attributes":{"objectType":"Subscription"}}';	
			if(req.getEndpoint().contains('availabilities'))
            {
                jsonResponse = '{"id":"DG7GMGF0DT7D","productId":"DG7GMGF0L4TL","skuId":"0003","catalogItemId":"DG7GMGF0L4TL:0003:DG7GMGF0DT7D","defaultCurrency":{"code":"AUD","symbol":"$"},"segment":"commercial","country":"AU","isPurchasable":true,"isRenewable":false,"renewalInstructions":[],"links":{"self":{"uri":"/products/DG7GMGF0L4TL/skus/0003/availabilities/DG7GMGF0DT7D?country=AU","method":"GET","headers":[]}},"product":{"id":"DG7GMGF0L4TL","title":"Windows 11 GGWA","description":"description","productType":{"id":"Software","displayName":"Software"},"isMicrosoftProduct":true,"publisherName":"Microsoft","links":{"skus":{"uri":"/products/DG7GMGF0L4TL/skus?country=AU","method":"GET","headers":[]},"self":{"uri":"/products/DG7GMGF0L4TL?country=AU","method":"GET","headers":[]}}},"sku":{"id":"0003","productId":"DG7GMGF0L4TL","title":"Windows GGWA - Windows 11 Pro - Legalization Get Genuine","description":"description","minimumQuantity":1,"maximumQuantity":2147483647,"isTrial":false,"supportedBillingCycles":["one_time"],"purchasePrerequisites":["MicrosoftCloudAgreement"],"inventoryVariables":[],"provisioningVariables":[],"actions":["Refund"],"dynamicAttributes":{"isMicrosoftProduct":true,"licenseType":"On-premise"},"links":{"availabilities":{"uri":"/products/DG7GMGF0L4TL/skus/0003/availabilities?country=AU","method":"GET","headers":[]},"self":{"uri":"/products/DG7GMGF0L4TL/skus/0003?country=AU","method":"GET","headers":[]}}}}';
            }
            res.setBody(jsonResponse);
            return res;
        }
    }
     public class MockHttpResponseGenerator1 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
           // res.getStatus('test');
            res.setStatus('Test');
            //String jsonResponse = '{"totalCount":2,"items":[{"companyProfile":{"domain":"example1.com","tenantId":"abc123","companyName":"Example Company 1"}}},{"companyProfile":{"domain":"example2.com","tenantId":"xyz456","companyName":"Example Company 2"}}],"links":{"self":{"uri":"/customers","method":"GET","headers":[]}},"attributes":{"objectType":"customerCollection"}}';
            //String jsonResponse ='{ "items": [ { "id": "SkU1234", "offerId": "PROD406", "offerName": "Software Product 1", "friendlyName": "Description of Product 1", "quantity": 1, "unitType": 10, "hasPurchasableAddons": false, "creationDate": "http://example.com/terms", "effectiveStartDate": "Monthly", "commitmentEndDate": "test", "commitmentEndDateTime": "acdsf" } ], "quantity": 5, "billingCycleEndDate": "2023-12-31", "effectiveStartDate": "2023-01-01", "billingCycle": "Monthly", "termDuration": "1 year", "Account__c": "AccountID123", "contact__c": "ContactID456", "Subscription__c": "SubscriptionID789" }';
            string jsonResponse = '{ "Items": [ { "id": "4064e4f11fa3","lineItems": [{"lineItemNumber": 0, "offerId": "DG7GMGF0MF3T:0002:DG7GMGF0DV4G","subscriptionId": "14ad7033-2501-4c3e-cb47-9cbdafe123f0","termDuration": "","transactionType": "New","friendlyName": "SQL Server 2022 - 1 User CAL"}]}]}';	
            
            res.setBody(jsonResponse);
            return res;
        }
    }
}