@isTest
public class NewSubscriptionControllerTest {
    
    @testSetup static void makeData() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        //Create Product
        String recordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
        String accountResellerRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();
        String contactRecordTypeID = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        UserRole r1 = [SELECT Id,name FROM UserRole limit 1];
        User thisUser = new User(Id=UserInfo.getUserId());
        thisUser.UserRoleId = r1.id;
        update thisUser;
        
        System.runAs(thisUser)
        {
            
            Account a=new Account();
            a.Name = 'Test Reseller';
            a.RecordTypeId = accountResellerRecordTypeID;
            a.Microsoft_ID__c = 'testMicro123';
            insert a;
            
            Account aChild = new Account();
            aChild.Name = 'Test Reseller Child';
            aChild.RecordTypeId = accountResellerRecordTypeID;
            aChild.Microsoft_ID__c = 'testMicro123child';
            aChild.ParentId = a.id;
            insert aChild;
            
            Contact con = new Contact();
            con.AccountId = a.Id;
            con.LastName = 'Test Customer';
            con.MobilePhone = '8671367132';
            con.Email = 'test@gmail.com';
            con.RecordTypeId = contactRecordTypeID;
            con.MailingCity = 'test';
            con.MailingPostalCode = '2021';
            con.MailingState = 'Victoria';
            con.MailingCountryCode = 'AU';
            insert con;
            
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
            
            tempUser.ContactId =con.Id;
            // tempUser.AccountId = a.Id;
            
            insert tempUser;
            Subscription__c sub = new Subscription__c();
            sub.Account__c = a.Id;
            sub.Contact__c = con.Id;
            sub.Microsoft_ID__c = '13412-3r4324-234532';
            Insert sub;
            Subscription_Line_Item__c subLine = new Subscription_Line_Item__c();
            subLine.Subscription__c = sub.Id;
            subLine.Account__c = a.Id;
            subLine.Name = 'Test Subs';
            subLine.Subscription_Name_2__c = 'ekhbzclkjashcblwiudhfqxkjnedfluiqewhfxkjqnewfouqewhfkjwenfxqliuwegfxiylqewgdxuykweqyqwegdxyqwexywkgedqkygxedjhcrgtrqjhxd g gfeqkwegx jfgqegfqew fxjqh gfeqwgfkuyeqbdx bqkuwe ewyg dqukew';
            subLine.SubscriptionId__c = '037e30ef-f375-443b5-c739-31493f83fec';
            subLine.CatalogItemId__c = 'CFQ7TTC0LFDZ:0001:CFQ7TTC13JWF';
            subLine.CatalogItemId_AU__c = 'CFQ7TTC0LFDZ:0001:CFQ7TTC13JT1';
            subLine.Actual_Start_Date__c = System.today();
            subLine.Billing_Cycle_Start_Date__c = System.today();
            subLine.Billing_Cycle_End_Date__c = System.today().addDays(12);
            subLine.Auto_Renew__c = true;
            subLine.Quantity__c = 1;
            subLine.Unit_Price__c = 2.6;
            subLine.Billing_Frequency__c = 'Monthly';
            subLine.Term_Duration__c = 'P1M';
            subLine.scheduled_Next_Billing_Cycle__c = 'Monthly';
            subLine.scheduled_Next_End_Date__c = System.today().addDays(30);
            subLine.scheduled_Next_Quantity__c = 2;
            subLine.scheduled_Next_Term_Duration__c = 'P1Y';
            insert subLine;
            Product2 prod = new Product2(
                Name = '365 Microsoft commercial',
                Family = 'OnlineService',
                recordTypeId = recordTypeId,
                Unit_Price__c = 1020,
                CatalogItemId__c = '1241431cdwvcwev',
                Minimum_Quantity__c = '4',
                Term_Duration__c = 'P1M',
                ProductCode = 'testProductCode',
                Segment__c = 'Commercial',
                IsAddOn__c = true,
                Billing_Type__c = 'Monthly'
            	);
            Insert prod;  
            
            Product2 prodSoftware = new Product2(
                Name = '365 Microsoft commercial software',
                Family = 'Software',
                recordTypeId = recordTypeId,
                Unit_Price__c = 1020,
                CatalogItemId__c = '1241431cdwvcwev',
                Minimum_Quantity__c = '4',
                Term_Duration__c = 'P1M',
                ProductCode = 'testProductCode123',
                IsAddOn__c = true,
                Segment__c = 'Commercial',
                SKU_ID__c = '0001',
                Billing_Type__c = 'Monthly'
            	);
            Insert prodSoftware;
            
            Pricebook2 customPricebook = new Pricebook2(
                Name = 'Reseller PBasd',
                Account__c = a.Id,
                IsActive = true);
            insert customPricebook;
            
            /* Create Standard Pricebook Entry*/
            PricebookEntry pbe1 = new PricebookEntry(
                Pricebook2Id = Test.getStandardPricebookId(),
                Product2Id = prod.Id,
                UnitPrice = 1020,
                //Addon_Unit_Price__c = 1020,
                IsActive = true
            );
            Insert pbe1;
            
            PricebookEntry pbeSoftware1 = new PricebookEntry(
                Pricebook2Id = Test.getStandardPricebookId(),
                Product2Id = prodSoftware.Id,
                UnitPrice = 1020,
                //Addon_Unit_Price__c = 1020,
                IsActive = true
            );
            Insert pbeSoftware1;
            /* Create Custom Pricebook Entry*/
            PricebookEntry pbe = new PricebookEntry(
                Pricebook2Id = customPricebook.Id,
                Product2Id = prod.Id,
                UnitPrice = 1020,
                //Addon_Unit_Price__c = 1019,
                IsActive = true
            );
            Insert pbe;
            
            PricebookEntry pbesoftwareCus = new PricebookEntry(
                Pricebook2Id = customPricebook.Id,
                Product2Id = prodSoftware.Id,
                UnitPrice = 1020,
                //Addon_Unit_Price__c = 1019,
                IsActive = true
            );
            Insert pbesoftwareCus;
        }
        
    }
    @isTest
    public static void createSubscriptionTest(){  
        Map<String,GetSubscriptionMSWrapper> mapResponse = new Map<String,GetSubscriptionMSWrapper>();        
        Map<String, String> mapAccount = new Map<String, String>();
        Map<String,GetSubscriptionMSWrapper> mapResponse1 = new Map<String,GetSubscriptionMSWrapper>();
        contact contObj = [Select id,Account.Microsoft_ID__c,AccountId from contact where lastName = 'Test Customer' Limit 1];		
        Subscription__c sub = [Select id,contact__c,SubscriptionId__c from Subscription__c where contact__c =: contObj.Id LIMIT 1];      
        Subscription_Line_Item__c subLine = [SELECT id,SubscriptionId__c from Subscription_Line_Item__c where Subscription__c =: sub.Id LIMIT 1];        
        set<string> sid = new set<string>();
        sid.add(sub.id); 
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator2());    
        NewSubscriptionController.createsubscriptionLine(sid,'test');
        String json = '{"Items": [ { "id": "2d3958bb-754b-4f79-c10b-f3400046a91c", "offerId": "OfferId456:OfferId456", "offerName": "Offer NameOffer NameOffer NameOffer NameOffer NameOffer NameOffer NameOffer Name", "friendlyName": "FriendlyName", "productType": {"id":"Software","displayName":"Software"}, "quantity": 5, "unitType": "UnitType", "hasPurchasableAddons": true, "creationDate": "2023-01-01", "effectiveStartDate": "2023-01-01", "commitmentEndDate": "2024-01-01", "commitmentEndDateTime": "2024-01-01T00:00:00Z", "cancellationAllowedUntilDate": "2023-12-01", "billingCycleEndDate": "2023-12-31", "billingCycleEndDateTime": "2023-12-31T23:59:59Z", "status": "Active", "autoRenewEnabled": true, "scheduledNextTermInstructions": { "quantity": 2, "instruction": "NextTermInstructions", "product": { "billingCycle": "Monthly", "termDuration": "P1y" } }, "isTrial": true, "billingType": "Monthly", "billingCycle": "Monthly", "termDuration": "P1M", "renewalTermDuration": "1 year", "refundOptions": [ { "option": "Option1" }, { "option": "Option2" } ], "isMicrosoftProduct": true, "partnerId": "PartnerId789", "attentionNeeded": false, "actionTaken": true, "contractType": "ContractType", "links": { "sku": { "uri": "/subscriptions" }, "product": { "uri": "/subscriptions" }, "self": { "uri": "/subscriptions", "method": "GET", "headers": [] } }, "publisherName": "PublisherName", "orderId": "OrderId123", "attributes": { "attribute": "Attribute" } } ] }';
        GetSubscriptionMSWrapper subWrapper = (GetSubscriptionMSWrapper)System.JSON.deserialize(json, GetSubscriptionMSWrapper.class);
        mapResponse1.put(subLine.SubscriptionId__c,new GetSubscriptionMSWrapper());
        mapResponse.put('13412-3r4324-234532',new GetSubscriptionMSWrapper());
        mapResponse.put('testMicro123',subWrapper);  
        mapAccount.put('test',contObj.AccountId);
        //Test.setMock(HttpCalloutMock.class, new CheckProductMsAvaBatch_AUTest.MockHttpResponseGenerator());                
        test.startTest();
        //NewSubscriptionController.createSubscription(mapResponse, mapAccount, mapResponse1);   
        String json1 = '{"Items": [ { "id": "037e30ef-f375-443b5-c739-31493f83fec", "offerId": "OfferId456:OfferId456", "offerName": "Offer NameOffer NameOffer NameOffer NameOffer NameOffer NameOffer NameOffer Name", "friendlyName": "FriendlyName", "productType": {"id":"Software","displayName":"Software"}, "quantity": 5, "unitType": "UnitType", "hasPurchasableAddons": true, "creationDate": "2023-01-01", "effectiveStartDate": "2023-01-01", "commitmentEndDate": "2024-01-01", "commitmentEndDateTime": "2024-01-01T00:00:00Z", "cancellationAllowedUntilDate": "2023-12-01", "billingCycleEndDate": "2023-12-31", "billingCycleEndDateTime": "2023-12-31T23:59:59Z", "status": "Active", "autoRenewEnabled": true, "scheduledNextTermInstructions": { "quantity": 2, "instruction": "NextTermInstructions", "product": { "billingCycle": "Monthly", "termDuration": "P1y" } }, "isTrial": true, "billingType": "Monthly", "billingCycle": "Monthly", "termDuration": "P1M", "renewalTermDuration": "1 year", "refundOptions": [ { "option": "Option1" }, { "option": "Option2" } ], "isMicrosoftProduct": true, "partnerId": "PartnerId789", "attentionNeeded": false, "actionTaken": true, "contractType": "ContractType", "links": { "sku": { "uri": "/subscriptions" }, "product": { "uri": "/subscriptions" }, "self": { "uri": "/subscriptions", "method": "GET", "headers": [] } }, "publisherName": "PublisherName", "orderId": "OrderId123", "attributes": { "attribute": "Attribute" } } ] }';
        GetSubscriptionMSWrapper subWrapper1 = (GetSubscriptionMSWrapper)System.JSON.deserialize(json1, GetSubscriptionMSWrapper.class);
        mapResponse.put('testMicro123',subWrapper1);  
        //NewSubscriptionController.createSubscription(mapResponse, mapAccount, mapResponse1);   
        
        test.stopTest();                                
    }   
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            String jsonResponse = '{"id":"8dc30d00-6320-4274-a784-95eb23bef4ca","commerceId":"861fd0bf-145a-41c2-ab66-29ddbaefccb7","companyProfile":{"tenantId":"8dc30d00-6320-4274-a784-95eb23bef4ca","domain":"Vodafonepngapitestgirikon.onmicrosoft.com","companyName":"Girikon"},"billingProfile":{"id":"PWJ4-DK73-BG7-AJ4D-SGB","email":"rohit.dua@informa.com","culture":"en-AU","language":"en","companyName":"Girikon","defaultAddress":{"country":"AU","region":"delhi","city":"delhi","state":"delhi","addressLine1":"ROhini","postalCode":"1234","firstName":"rohit1","lastName":"duaapihit","phoneNumber":"8588007709"}},"relationshipToPartner":"reseller","tags":[],"links":{"self":{"uri":"/customers/8dc30d00-6320-4274-a784-95eb23bef4ca","method":"GET","headers":[]}},"attributes":{"objectType":"Customer"}}';
            res.setBody(jsonResponse);
            return res;
        }
    }
    public class MockHttpResponseGenerator1 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            string jsonResponse = '{ "orders": [ { "id": "4064e4f11fa31","lineItems": [{"lineItemNumber": 0, "offerId": "DG7GMGF0MF3T:0002:DG7GMGF0DV4G","subscriptionId": "14ad7033-2501-4c3e-cb47-9cbdafe123f0","termDuration": "","transactionType": "New","friendlyName": "SQL Server 2022 - 1 User CAL"}]}]}';	
            res.setBody(jsonResponse);
            return res;
        }
    }
    public class MockHttpResponseGenerator2 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(202);
            string jsonResponse = '{ "id": "2d3958bb-754b-4f79-c10b-f3400046a91c", "offerId": "OfferId456:OfferId456", "offerName": "Offer NameOffer NameOffer NameOffer NameOffer NameOffer NameOffer NameOffer Name", "friendlyName": "FriendlyName", "productType": {"id":"Software","displayName":"Software"}, "quantity": 5, "unitType": "UnitType", "hasPurchasableAddons": true, "creationDate": "2023-01-01", "effectiveStartDate": "2023-01-01", "commitmentEndDate": "2024-01-01", "commitmentEndDateTime": "2024-01-01T00:00:00Z", "cancellationAllowedUntilDate": "2023-12-01", "billingCycleEndDate": "2023-12-31", "billingCycleEndDateTime": "2023-12-31T23:59:59Z", "status": "Active", "autoRenewEnabled": true, "scheduledNextTermInstructions": { "instruction": "NextTermInstructions", "product": { "billingCycle": "Monthly" } }, "isTrial": false, "billingType": "Monthly", "billingCycle": "Monthly", "termDuration": "P1M", "renewalTermDuration": "1 year", "refundOptions": [ { "option": "Option1" }, { "option": "Option2" } ], "isMicrosoftProduct": true, "partnerId": "PartnerId789", "attentionNeeded": false, "actionTaken": true, "contractType": "ContractType", "links": { "sku": { "uri": "/subscriptions" }, "product": { "uri": "/subscriptions" },"availability":{"uri":"/products/DG7GMGF0M7XW/skus/0002/availabilities/DG7GMGF0DSGF?country=FJ","method":"GET","headers":[]}, "self": { "uri": "/subscriptions", "method": "GET", "headers": [] } }, "publisherName": "PublisherName", "orderId": "OrderId123", "attributes": { "attribute": "Attribute" } }} ';	
            res.setBody(jsonResponse);
            return res;
        }
    }
    
    @isTest
    public static void newSubscriptionTest(){        
        String userId = [Select Id From User Where LastName = 'lastName'].Id;
        Contact con = new Contact();
        // con.AccountId = acc.Id;
        con.LastName = 'Test Customer';
        con.MobilePhone = '8671367132';
        con.Email = 'test@gmail.com';
        //con.RecordTypeId = contactRecordTypeID;
        con.MailingCity = 'test';
        con.MailingPostalCode = '2021';
        con.MailingState = 'Victoria';
        con.MailingCountryCode = 'Au';
        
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
        //String result = createCustomerMS.createNewCustomer(JSON.serialize(testWrapper), userId);
        
        List<NewSubscriptionController.Wrapper>  prodList = new List<NewSubscriptionController.Wrapper>();
        NewSubscriptionController.Wrapper prod = new NewSubscriptionController.Wrapper();
        prod.prodCode = 'DCEGASRFDSDV2';
        prod.productName = 'Microsoft';
        prod.productCode = 'DCEGASRFcadDSDV2';
        prod.unitPrice = 10.2;
        prod.quantity = 10;
        prod.totalPrice = 100.2;
        prod.billingFrq = 'Monthly';
        prod.termDuration = 'P1M';
        prod.catalogItemId = '34235dsfs';
        prod.istrail = true;
        prodList.add(prod);
        NewSubscriptionController.Wrapper prod1 = new NewSubscriptionController.Wrapper();
        prod1.prodCode = 'DCEGASRFDSDV2';
        prod1.productName = 'Microsoft';
        prod1.productCode = 'DCEGASRFcadDSDV2';
        prod1.unitPrice = 10.2;
        prod1.quantity = 10;
        prod1.totalPrice = 100.2;
        prod1.billingFrq = 'Monthly';
        prod1.termDuration = 'P1Y';
        prod1.catalogItemId = '34235dsfs';
        prod1.category = 'software';
        prod1.istrail = true;
        prodList.add(prod1);
        NewSubscriptionController.Wrapper prod3 = new NewSubscriptionController.Wrapper();
        prod3.prodCode = 'DCEGASRFDSDV2';
        prod3.productName = 'Microsoft';
        prod3.productCode = 'DCEGASRFcadDSDV2';
        prod3.unitPrice = 10.2;
        prod3.quantity = 10;
        prod3.totalPrice = 100.2;
        prod3.billingFrq = 'Monthly';
        prod3.termDuration = 'P3Y';
        prod3.category = 'OnlineService';
        prod3.catalogItemId = '34235dsfs';
        prod3.istrail = true;
        prodList.add(prod3);
        NewSubscriptionController.Wrapper prod4 = new NewSubscriptionController.Wrapper();
        prod4.prodCode = 'DCEGASRFDSDV2';
        prod4.productName = 'Microsoft';
        prod4.productCode = 'DCEGASRFcadDSDV2';
        prod4.unitPrice = 10.2;
        prod4.quantity = 10;
        prod4.totalPrice = 100.2;
        prod4.billingFrq = 'Monthly';
        prod4.termDuration = 'One Time';
        prod4.catalogItemId = '34235dsfs';
        prod4.istrail = true;
        prodList.add(prod4);
        String accId = [Select Id From Account where name ='Test Reseller'].Id;
        System.debug(json.serialize('prodListprodList'+prodList));
        Test.setMock(HttpCalloutMock.class, new CheckProductMsAvaBatch_AUTest.MockHttpResponseGenerator());                
        test.startTest();
        NewSubscriptionController.newSubscription(json.serialize(prodList), accId);        
        test.stopTest();                                
    }   
    @isTest
    public static void createCartlinesTest(){                
        Map<String, List<SubscriptionWrapper.LineItemWrapper>> mapLinesWrapper = new Map<String, List<SubscriptionWrapper.LineItemWrapper>>();
        String access_token = '';
        List<NewSubscriptionController.Wrapper> wrapperPrd = new List<NewSubscriptionController.Wrapper>();
        ProductAvaibilitesWrapper.Terms terms1 = new ProductAvaibilitesWrapper.Terms();
        terms1.id = '67ygcts7b8';
        terms1.billingCycle = 'india';
        terms1.description = 'for Test class';	
        List<ProductAvaibilitesWrapper.Terms> termList = new List<ProductAvaibilitesWrapper.Terms>{terms1};            
            contact contObj = [Select id,Account.Microsoft_ID__c from contact where lastName = 'Test Customer' Limit 1];
        SubscriptionWrapper.LineItemWrapper item2 = new SubscriptionWrapper.LineItemWrapper();
        item2.id = 221;
        item2.catalogItemId = 'CFQ7TTC0MFT2';
        item2.termDuration = '435ff6bcu';
        //item2.commitmentEndDate = 'asd';
        //item2.commitmentEndDateTime = 'asd';
        mapLinesWrapper.put(contObj.Account.Microsoft_ID__c,new List<SubscriptionWrapper.LineItemWrapper> {item2});
        //Test.setMock(HttpCalloutMock.class, new CheckProductMsAvaBatch_AUTest.MockHttpResponseGenerator(201,'first'));
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator1());
        test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator1());
        NewSubscriptionController.createCartlines(mapLinesWrapper, access_token, wrapperPrd, contObj);        
        test.stopTest();                                
    }    
    @istest
    public static void getProductDtlTest(){
        Set<String> productCode = new Set<String>();
        Product2 prod = [Select id,ProductCode from Product2 where ProductCode <> null LIMIT 1];
        productCode.add(prod.ProductCode);
        NewSubscriptionController.getProductDtl(productCode);
    }
    @istest
    public static void fetchAllProductsTest(){
        String userId = [Select Id From account Where Name = 'Test Reseller Child'].Id;
        NewSubscriptionController.fetchAllProducts('','OnlineService','P1M',userId,'true','');        
    }
}