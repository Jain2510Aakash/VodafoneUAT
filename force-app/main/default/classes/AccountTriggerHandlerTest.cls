@isTest
private class AccountTriggerHandlerTest {
    public static string  gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
    
    @Testsetup 
    static void setup(){
        Test.setMock(HttpCalloutMock.class, new GetProductMsHttpCalloutMock('{ "id": "4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "commerceId": "b9ea573b-e8a5-4776-be11-878887209549", "companyProfile": { "tenantId": "4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "domain": "DM0309.onmicrosoft.com", "companyName": "FOSSIL", "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a/profiles/company", "method": "GET", "headers": [] } }, "attributes": { "objectType": "CustomerCompanyProfile" } }, "billingProfile": { "id": "BQZB-F667-BG7-AJ4D-SGB", "email": "tim.cookinvalid11@gmail.com", "culture": "en-AU", "language": "en", "companyName": "FOSSIL NEW", "defaultAddress": { "country": "AU", "region": "Victoria", "city": "Glenroy", "state": "Victoria", "addressLine1": "135 Melbourne Avenue New", "postalCode": "3047", "firstName": "Tim", "lastName": "Cook", "phoneNumber": "7598345111" }, "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a/profiles/billing", "method": "GET", "headers": [] } }, "attributes": { "etag": "BQZB-F667-BG7-AJ4D-SGB__7__2", "objectType": "CustomerBillingProfile" } }, "relationshipToPartner": "reseller", "tags": [], "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "method": "GET", "headers": [] } }, "attributes": { "objectType": "Customer" } }',201));
        
        Schema.SObjectType productType = Product2.sObjectType;
        Map<String, Schema.RecordTypeInfo> rtMapByName1 = productType.getDescribe().getRecordTypeInfosByName();
        Schema.RecordTypeInfo rtInfo  = rtMapByName1.get('Microsoft');
        String productRecordTypeId = rtInfo.getRecordTypeId();
        
        Schema.SObjectType accountType = Account.sObjectType;
        Map<String, Schema.RecordTypeInfo> rtMapByName = accountType.getDescribe().getRecordTypeInfosByName();
        Schema.RecordTypeInfo accountRecordTypeInfo  = rtMapByName.get('MS Customer');
        String accountRecordTypeId = accountRecordTypeInfo.getRecordTypeId();
        String contactRecordTypeID = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        
        Account testAccount = new Account(
            Name = 'Test Account 98',
            SubscriptionId__c = 'TestSubscriptionId11',
            Industry = 'Tourism & Trade',
            RecordTypeId = accountRecordTypeId,
            Software_Discount__c = 10.0,
            Service_Discount__c = 10.0,
            Microsoft_ID__c = '4ccc7d23-5398-488b-8fa7-c7916a4e5a2a'
        );
        insert testAccount;
        Contact con1 = new Contact();
        con1.AccountId = testAccount.Id;
        con1.firstName = 'TestFirstName';
        con1.LastName = 'Test Customer';
        con1.MobilePhone = '8671367132';
        con1.Email = 'test@gmail.com';
        con1.RecordTypeId = contactRecordTypeID;
        con1.MailingCity = 'test';
        con1.MailingPostalCode = '2021';
        con1.MailingState = 'Queensland';
        con1.MailingCountry = 'Australia';
        insert con1;
        Account testAccount2 = new Account(
            Name = 'Test Account 34',
            SubscriptionId__c = 'TestSubscriptionId00',
            Industry = 'Tourism & Trade',
            RecordTypeId = accountRecordTypeId,
            Software_Discount__c = 10.0,
            Service_Discount__c = 10.0,
            Microsoft_ID__c = '4ccc7d23-5398-488b-8fa7-c7916a4e5a2a'            
        );
        insert testAccount2;
        Contact con = new Contact();
        con.AccountId = testAccount2.Id;
        con.firstName = 'TestFirstName';
        con.LastName = 'Test Customer';
        con.MobilePhone = '8671367132';
        con.Email = 'test@gmail.com';
        con.RecordTypeId = contactRecordTypeID;
        con.MailingCity = 'test';
        con.MailingPostalCode = '2021';
         con.MailingState = 'Queensland';
        con.MailingCountry = 'Australia';
        insert con;
        Product2 product1 = new Product2();
        product1.Name = 'test product 5';
        product1.RecordTypeId = productRecordTypeId;
        product1.Price_Type__c = 'Monthly';
        product1.Family = 'ICT';
        product1.ERP_Price__c = 789;
        insert product1;     
        
        Pricebook2 testPricebook = new Pricebook2(
            Name = 'Test Pricebook 12', 
            IsActive = true,
            Account__c = testAccount2.Id
            
        );
        insert testPricebook;
        
        Id standardPricebookId = Test.getStandardPricebookId();
        PricebookEntry productPriceBook = new PricebookEntry();
        productPriceBook.Pricebook2Id = standardPricebookId;
        productPriceBook.Product2Id = product1.Id;
        productPriceBook.UnitPrice = 300;
        productPriceBook.Product_Family__c = 'software';
        productPriceBook.IsActive = true;
        // productPriceBook.Pricebook2Id = testPricebook.Id;
        insert productPriceBook;
        
        
        PricebookEntry customProductPriceBook = new PricebookEntry(
            Pricebook2Id = testPricebook.Id,
            Product2Id = product1.Id,
            UnitPrice = 400,
            Product_Family__c = 'software',
            IsActive = true
        );
        insert customProductPriceBook;
        
        
        Product2 product2 = new Product2();
        product2.Name = 'test product 95';
        product2.RecordTypeId = productRecordTypeId;
        product2.Price_Type__c = 'Monthly';
        product2.Family = 'ICT';
        product2.ERP_Price__c = 789;
        insert product2;     
        
        Pricebook2 testPricebook1 = new Pricebook2(
            Name = 'Test Pricebook 123', 
            IsActive = true,
            Account__c = testAccount2.Id
            
        );
        insert testPricebook1;
        
        
        PricebookEntry productPriceBook1 = new PricebookEntry();
        productPriceBook1.Pricebook2Id = standardPricebookId;
        productPriceBook1.Product2Id = product2.Id;
        productPriceBook1.UnitPrice = 300;
        productPriceBook1.Product_Family__c = 'software';
        productPriceBook1.IsActive = true;
        // productPriceBook.Pricebook2Id = testPricebook.Id;
        insert productPriceBook1;
        
        
        PricebookEntry customProductPriceBook1 = new PricebookEntry(
            Pricebook2Id = testPricebook1.Id,
            Product2Id = product1.Id,
            UnitPrice = 400,
            Product_Family__c = 'OnlineService',
            IsActive = true
        );
        insert customProductPriceBook1;
    }
    
    @isTest
    static void updateAccount() {
        Test.setMock(HttpCalloutMock.class, new GetProductMsHttpCalloutMock('{ "id": "4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "commerceId": "b9ea573b-e8a5-4776-be11-878887209549", "companyProfile": { "tenantId": "4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "domain": "DM0309.onmicrosoft.com", "companyName": "FOSSIL", "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a/profiles/company", "method": "GET", "headers": [] } }, "attributes": { "objectType": "CustomerCompanyProfile" } }, "billingProfile": { "id": "BQZB-F667-BG7-AJ4D-SGB", "email": "tim.cookinvalid11@gmail.com", "culture": "en-AU", "language": "en", "companyName": "FOSSIL NEW", "defaultAddress": { "country": "AU", "region": "Victoria", "city": "Glenroy", "state": "Victoria", "addressLine1": "135 Melbourne Avenue New", "postalCode": "3047", "firstName": "Tim", "lastName": "Cook", "phoneNumber": "7598345111" }, "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a/profiles/billing", "method": "GET", "headers": [] } }, "attributes": { "etag": "BQZB-F667-BG7-AJ4D-SGB__7__2", "objectType": "CustomerBillingProfile" } }, "relationshipToPartner": "reseller", "tags": [], "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "method": "GET", "headers": [] } }, "attributes": { "objectType": "Customer" } }',201));        
        List<Account> testAccount = [SELECT Id,SubscriptionId__c FROM Account WHERE Name = 'Test Account 34' limit 1];
        System.debug('testAccount'+testAccount);
        testAccount[0].Name = 'test456';
        
        testAccount[0].Software_Discount__c = 20.0;
        testAccount[0].Service_Discount__c = 20.0;
        Test.setMock(HttpCalloutMock.class, new GetProductMsHttpCalloutMock('{ "id": "4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "commerceId": "b9ea573b-e8a5-4776-be11-878887209549", "companyProfile": { "tenantId": "4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "domain": "DM0309.onmicrosoft.com", "companyName": "FOSSIL", "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a/profiles/company", "method": "GET", "headers": [] } }, "attributes": { "objectType": "CustomerCompanyProfile" } }, "billingProfile": { "id": "BQZB-F667-BG7-AJ4D-SGB", "email": "tim.cookinvalid11@gmail.com", "culture": "en-AU", "language": "en", "companyName": "FOSSIL NEW", "defaultAddress": { "country": "AU", "region": "Victoria", "city": "Glenroy", "state": "Victoria", "addressLine1": "135 Melbourne Avenue New", "postalCode": "3047", "firstName": "Tim", "lastName": "Cook", "phoneNumber": "7598345111" }, "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a/profiles/billing", "method": "GET", "headers": [] } }, "attributes": { "etag": "BQZB-F667-BG7-AJ4D-SGB__7__2", "objectType": "CustomerBillingProfile" } }, "relationshipToPartner": "reseller", "tags": [], "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "method": "GET", "headers": [] } }, "attributes": { "objectType": "Customer" } }'));
        test.starttest();
        update testAccount;
        test.stoptest();
        
    }
    
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            // res.getStatus('test');
            res.setStatus('Test');
            
            
            string jsonResponse = '{ "totalCount": 1, "items": [ { "supportedBillingCycles": ["annual", "monthly"], "title": "ItemName", "id": "DG7GMGF0CZMR", "productId": "DG7GMGF0D5SL", "skuId": "0006", "catalogItemId": "DG7GMGF0D5SL:0006:DG7GMGF0CZMR", "defaultCurrency": { "code": "AUD", "symbol": "$" }, "segment": "commercial", "country": "AU", "isPurchasable": true, "isRenewable": true, "renewalInstructions": [ { "applicableTermIds": ["ah6c6otn9oko"], "renewalOptions": [ { "renewToId": "DG7GMGF0D5SL:0006", "isAutoRenewable": true } ] }, { "applicableTermIds": ["gmxr7cz58x7o"], "renewalOptions": [ { "renewToId": "DG7GMGF0D5SL:0006", "isAutoRenewable": true } ] } ], "terms": [ { "id": "ah6c6otn9oko", "duration": "P1Y", "description": "One-Year commitment for monthly/yearly billing", "billingCycle": "Annual", "cancellationPolicies": [{}] }, { "id": "gmxr7cz58x7o", "duration": "P1Y", "description": "One-Year commitment for monthly/yearly billing", "billingCycle": "Monthly", "cancellationPolicies": [{}] } ], "links": { "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities/DG7GMGF0CZMR?country=AU", "method": "GET", "headers": [] } }, "product": { "id": "DG7GMGF0D5SL", "title": "Windows Rights Management Services CAL 2022", "description": "A Client Access License (CAL) is required for each user or device that accesses the server software.", "productType": { "id": "Software", "displayName": "Software" }, "isMicrosoftProduct": true, "publisherName": "Microsoft", "links": { "skus": { "uri": "/products/DG7GMGF0D5SL/skus?country=AU", "method": "GET", "headers": [] }, "self": { "uri": "/products/DG7GMGF0D5SL?country=AU", "method": "GET", "headers": [] } } }, "sku": { "id": "0006", "productId": "DG7GMGF0D5SL", "title": "Windows Server 2022 RMS CAL - 1 Device CAL - 1 year", "description": "A Rights Management Services (RMS) Client Access License (CAL) and a Windows Server Client Access License (CAL) is required for each user or device that accesses the Rights Management Services software. Please purchase the appropriate number of user or device CALs for each user or device that accesses the Rights Management Services software. This is a one-year subscription to an RMS device CAL.", "minimumQuantity": 1, "maximumQuantity": 2147483647, "isTrial": false, "supportedBillingCycles": ["annual", "monthly"], "purchasePrerequisites": ["MicrosoftCloudAgreement"], "inventoryVariables": [], "provisioningVariables": [], "actions": ["Refund"], "dynamicAttributes": { "isMicrosoftProduct": true, "duration": "1Year", "licenseType": "Cloud", "conversionTransferInstructions": [ { "transferToBigId": "DG7GMGF0D5SL:0006", "transferTiming": "Scheduled" } ] }, "links": { "availabilities": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities?country=AU", "method": "GET", "headers": [] }, "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006?country=AU", "method": "GET", "headers": [] } } }, "billingProfile": { "id": "12345", "email": "example@example.com", "culture": "en-US", "language": "English", "companyName": "ABC Company" } } ], "links": { "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities?country=AU", "method": "GET", "headers": [] } }, "attributes": { "objectType": "Collection" } } }';
            
            res.setBody(jsonResponse);
            return res;
        }
    }
    /*
@isTest
static void testUpdateAccount() {

Account acc = [select Id,Name FROM Account WHERE Name = 'Test Account 98'];
acc.Name = 'test 45';
update acc;
}*/
    
    @isTest
    static void testUpdateOwner() {
        Test.setMock(HttpCalloutMock.class, new GetProductMsHttpCalloutMock('{ "id": "4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "commerceId": "b9ea573b-e8a5-4776-be11-878887209549", "companyProfile": { "tenantId": "4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "domain": "DM0309.onmicrosoft.com", "companyName": "FOSSIL", "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a/profiles/company", "method": "GET", "headers": [] } }, "attributes": { "objectType": "CustomerCompanyProfile" } }, "billingProfile": { "id": "BQZB-F667-BG7-AJ4D-SGB", "email": "tim.cookinvalid11@gmail.com", "culture": "en-AU", "language": "en", "companyName": "FOSSIL NEW", "defaultAddress": { "country": "AU", "region": "Victoria", "city": "Glenroy", "state": "Victoria", "addressLine1": "135 Melbourne Avenue New", "postalCode": "3047", "firstName": "Tim", "lastName": "Cook", "phoneNumber": "7598345111" }, "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a/profiles/billing", "method": "GET", "headers": [] } }, "attributes": { "etag": "BQZB-F667-BG7-AJ4D-SGB__7__2", "objectType": "CustomerBillingProfile" } }, "relationshipToPartner": "reseller", "tags": [], "links": { "self": { "uri": "/customers/4ccc7d23-5398-488b-8fa7-c7916a4e5a2a", "method": "GET", "headers": [] } }, "attributes": { "objectType": "Customer" } }',201));
        
        Account testParentAccount = [SELECT Id from Account where name = 'Test Account 98' LIMIT 1];
        
        Profile pro1 = [select Id, Name From profile WHERE Name = 'Service Supervisor' limit 1];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@test.com',
            Username = 'testuser1ac@test.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = pro1.Id, // Replace with the ProfileId of Standard User
            EmailPreferencesAutoBcc = false,
            EmailPreferencesAutoBccStayInTouch = false,
            EmailPreferencesStayInTouchReminder = false
        );
        insert testUser;
        Account testChildAccount = [SELECT Id,name,OwnerId from Account where name = 'Test Account 34' LIMIT 1];
        testChildAccount.OwnerId = testUser.Id;
        testChildAccount.name = 'testupdated';
        Update testChildAccount;
        Map<Id, Account> oldMap = new Map<Id, Account>{testChildAccount.Id => testChildAccount};
            Map<Id, Account> newMap = new Map<Id, Account>{testChildAccount.Id => new Account(ParentId = testParentAccount.Id)};
                
                System.runAs(testUser) {
                    Test.startTest();
                    AccountTriggerHandler.UpdateOwner(oldMap, newMap);
                    Test.stopTest();
                }
        
        Account updatedChildAccount = [SELECT Id, OwnerId FROM Account WHERE Id = :testChildAccount.Id];
        System.assertEquals(testUser.Id, updatedChildAccount.OwnerId, 'The owner should have been updated');
    }
}