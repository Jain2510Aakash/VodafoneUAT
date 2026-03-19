/*
Created By          : Girikon (Mohd Sahil)
Created On          : Nov 16, 2023
@description        : This test class covered MySubscriptionController, ManageSubsWrapper, ManagedRenewal, and UpdateMicrosoftStatus.

Modification log --
Modified By         : 
Modified On         : 
@descrption         : 
*/
@isTest
public class MySubscriptionControllerTest {
    @TestSetUp
    static void makeData(){
        String recordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
        String accountResellerRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();
        String contactMSCutomerRecordTypeID = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        List<Subscription_Line_Item__c> subsList = new List<Subscription_Line_Item__c>();
        UserRole r1 = [SELECT Id,name FROM UserRole limit 1];
        system.debug('role: '+r1.name);
        User thisUser = new User(Id=UserInfo.getUserId());
        thisUser.UserRoleId = r1.id;
        update thisUser;
        Account a=new Account();
        System.runAs(thisUser)
        {
            a.Name = 'Test Reseller';
            a.Microsoft_ID__c = '820b5b9a-2e71-4d8d-b7eb-3a6a2d7a612c';
            a.RecordTypeId = accountResellerRecordTypeID;
            a.BillingCountryCode = 'AU';
            insert a;
            
            Contact portalContact = new contact(
                FirstName = 'test1',
                LastName = 'test2',
                Email = 'test1@gmail.com',
                AccountId = a.Id,
                MailingCity = 'test',
                MailingPostalCode = '2021',
                MailingState = 'Victoria',
                MailingCountry = 'Australia',
                recordTypeId = contactMSCutomerRecordTypeID
            );
            
            insert portalContact;
            
            // Query Community User Profile 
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
                Username = uniqueName + '@girikonsfdc' + orgId + '.org',  
                EmailEncodingKey = 'ISO-8859-1',  
                Alias = uniqueName.substring(18, 23),  
                TimeZoneSidKey = 'America/Los_Angeles',  
                LocaleSidKey = 'en_US',  
                LanguageLocaleKey = 'en_US',  
                ProfileId = profileId
            ) ; 
            
            tempUser.ContactId =portalContact.Id;
            //tempUser.AccountId = a.Id;
            
            insert tempUser;
            
            
            Product2 prod = new Product2(
                Name = '365 Microsoft commercial',
                Family = 'OnlineService',
                recordTypeId = recordTypeId,
                Unit_Price__c = 1020,
                CatalogItemId__c = '1241431cdwvcwev',
                Supported_Billing_Frequency__c = 'Monthly;Annual;Triennial');
            Insert prod;
            
            Pricebook2 customPricebook = new Pricebook2(
                Name = 'Reseller PB',
                Account__c = a.Id,
                IsActive = true
            );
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
            /* Create Custom Pricebook Entry*/
            PricebookEntry pbe = new PricebookEntry(
                Pricebook2Id = customPricebook.Id,
                Product2Id = prod.Id,
                UnitPrice = 1020,
                //Addon_Unit_Price__c = 1019,
                IsActive = true
            );
            Insert pbe;
            
            Subscription__c sub=new Subscription__c();
            sub.Account__c = a.Id;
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
            
            subsList.add(subLine);
            
            if(!subsList.isEmpty())
            {
                Insert subsList;
            }    
            //Negative test data
            Subscription_Line_Item__c subLine1 = new Subscription_Line_Item__c();
            subLine1.Subscription__c = sub.Id;
            subLine1.Account__c = a.Id;
            subLine1.Name = 'Negative Test';
            subLine1.Actual_Start_Date__c = System.today();
            subLine1.Billing_Cycle_Start_Date__c = System.today();
            subLine1.Billing_Cycle_End_Date__c = System.today().addDays(12);
            subLine1.Auto_Renew__c = true;
            subLine1.Is_Trail__c = true;
            subLine1.Quantity__c = 2;
            subLine1.Billing_Frequency__c = 'Annual';
            subLine1.Term_Duration__c = 'P3Y';
            insert subLine1;
            
            //With Product Supported billing frequency.
            Subscription_Line_Item__c subLine2 = new Subscription_Line_Item__c();
            subLine2.Subscription__c = sub.Id;
            subLine2.Account__c = a.Id;
            subLine2.Product__c = prod.Id;
            subLine2.Name = 'Supported Bill';
            subLine2.Actual_Start_Date__c = System.today();
            subLine2.Billing_Cycle_Start_Date__c = System.today();
            subLine2.Billing_Cycle_End_Date__c = System.today().addDays(12);
            subLine2.Auto_Renew__c = true;
            subLine2.Is_Trail__c = true;
            subLine2.Quantity__c = 2;
            subLine2.Billing_Frequency__c = 'Annual';
            subLine2.Term_Duration__c = 'P1Y';
            insert subLine2;
            
            //Term duration is one time.
            Subscription_Line_Item__c subLine3 = new Subscription_Line_Item__c();
            subLine3.Subscription__c = sub.Id;
            subLine3.Account__c = a.Id;
            //subLine3.Product__c = prod.Id;
            subLine3.Name = 'term one time';
            subLine3.Actual_Start_Date__c = System.today();
            subLine3.Billing_Cycle_Start_Date__c = System.today();
            subLine3.Billing_Cycle_End_Date__c = System.today().addDays(12);
            subLine3.Auto_Renew__c = true;
            subLine3.Is_Trail__c = true;
            subLine3.Quantity__c = 2;
            subLine3.Billing_Frequency__c = 'one_time';
            subLine3.Term_Duration__c = 'One Time';
            insert subLine3;
        }
    }
    
     public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(202);
            String jsonResponse = '{"Id":"9ecfc9fd-ea12-4bcf-cc50-9b0c94a0a762","FriendlyName":"Microsoft 365 Business Premium","Quantity":2,"Status":"Active","AutoRenewEnabled":"false","TermDuration":"P1M","BillingType":"1"}';
            res.setBody(jsonResponse);
            return res;
        }
    }
    
   
    @isTest
    public static void testGetSubscriptionLineItem()
    {
        //String contactRecordTypeID = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();

        String accId = [Select Id From Account Where Name =: 'Test Reseller'].Id;
        Subscription_Line_Item__c subId = [Select Id,Full_Name__c,Unit_Price__c,scheduled_Next_Term_Duration__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Account__r.BillingCountryCode,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Test Subs'];
        String subsName = [Select Name From Subscription__c].Name;
        String userId = [Select Id From User Where contact.AccountId =: accId].Id;
        String subNegativeId = [Select Id From Subscription_Line_Item__c Where Name =: 'Negative Test'].Id;
        String termOneTime = [Select Id From Subscription_Line_Item__c Where Name =: 'term one time'].Id;
        String supportedBill = [Select Id From Subscription_Line_Item__c Where Name =: 'Supported Bill'].Id;
   
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        List<Subscription_Line_Item__c> testList = MySubscriptionController.getSubscriptionLineItem(accId,'Active',false);
        //System.assertEquals(testList[0].Account__c, accId);
        List<Subscription__c> order = MySubscriptionController.orders(accId);
        System.assertEquals(order[0].Name, subsName);        
        List<Subscription__c> allOrders = MySubscriptionController.allOrders(userId,'');
        //System.assertEquals(allOrders[0].Account__r.Name, 'Test Reseller');
        List<Subscription_Line_Item__c> allSubscription = MySubscriptionController.allSubscriptionLineItem(userId,'','Active',false);
        //System.assertEquals(allSubscription[0].Account__r.Name, 'Test Reseller');
        ManageSubsWrapper manageValidation = MySubscriptionController.manageSubscriptionValidation(subId.Id);
        System.assertEquals(manageValidation.quantity, 1);
        
        ManageRenewal.ReturnWrapper renewal1 = ManageRenewal.getDetails(subId.Id);
        //System.assertEquals(manageValidation.quantity, 1);
        
        List<ManageRenewal.TermOption> renewal2 = ManageRenewal.getBillingOption('P1M','');
        System.assertEquals(renewal2[0].label, 'No Change');
        List<ManageRenewal.TermOption> renewal3 = ManageRenewal.getBillingOption('One Time','');
        System.assertEquals(renewal3[0].label, 'No Change');
        List<ManageRenewal.TermOption> renewal4 = ManageRenewal.getBillingOption('P1Y','Monthly;Triennial;Annual');
        System.assertEquals(renewal4[0].label, 'No Change');
        List<ManageRenewal.TermOption> renewal5 = ManageRenewal.getBillingOption('P3Y','Monthly;Triennial;Annual');
        System.assertEquals(renewal5[0].label, 'No Change');
        
        
        //Negative Test
        ManageSubsWrapper manageValidation1 = MySubscriptionController.manageSubscriptionValidation(subNegativeId);
        System.assertEquals(manageValidation1.quantity, 2);
        //Supported Billing
        ManageSubsWrapper manageValidation2 = MySubscriptionController.manageSubscriptionValidation(supportedBill);
        System.assertEquals(manageValidation2.quantity, 2);
        
        //term is one time
        ManageSubsWrapper manageValidation3 = MySubscriptionController.manageSubscriptionValidation(termOneTime);
        System.assertEquals(manageValidation3.quantity, 2);
        
        ManageSubsWrapper wrapper = new ManageSubsWrapper();
        wrapper.name = subId.Full_Name__c;
        wrapper.Id = subId.Id;
        wrapper.autoRenew = subId.Auto_Renew__c;
        wrapper.quantity = subId.Quantity__c;
        wrapper.microsoftId = subId.Account__r.Microsoft_ID__c;
        wrapper.billingFrq = subId.Billing_Frequency__c;
        wrapper.subscritptionId = subId.SubscriptionId__c;
        wrapper.catalogeId = subId.CatalogItemId__c;
        wrapper.catalogeId_AU = subId.CatalogItemId__c;
        wrapper.unitPrice = subId.Unit_Price__c;
        wrapper.scheduleNextBilling =subId.scheduled_Next_Billing_Cycle__c;
        wrapper.scheduleNextDate = subId.scheduled_Next_End_Date__c;
        wrapper.scheduleNextQuantity = subId.scheduled_Next_Quantity__c;
        wrapper.scheduleNextTerm = subId.scheduled_Next_Term_Duration__c;
        //String json = JSON.Serialize(wrapper);
        String statusCode = MySubscriptionController.updateSubscriptionLineItem(wrapper);
        //System.assertEquals(statusCode,'Success');

        Test.stopTest();
    }
     
    public class MockHttpResponseGenerator1 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            String jsonResponse = '{"scheduledNextTermInstructions": {"product": { "productId": "CFQ7TTC0LH9J", "skuId": "0001","availabilityId": "CFQ7TTC0QZB7","billingCycle": "monthly", "termDuration": "P1Y" }, "quantity": 1}}';
            res.setBody(jsonResponse);
            return res;
        }
    }
    
    @isTest
    public static void testManageRenewal()
    {
        
        Subscription_Line_Item__c subId = [Select Id,Full_Name__c,Unit_Price__c,scheduled_Next_Term_Duration__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Account__r.BillingCountryCode,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Test Subs'];
        String[] code = subId.CatalogItemId__c.split(':');
        //String data={productId:catData[0],skuId:catData[1],availabilityId:catData[2],billingCycle:freq,termDuration:term};
    	ManageRenewal.product prd = new ManageRenewal.product();
        prd.productId = code[0];
        prd.skuId = code[1];
        prd.availabilityId = code[2];
        prd.billingCycle = subId.Billing_Frequency__c;
        prd.termDuration = subId.Term_Duration__c;
        
		Subscription_Line_Item__c updateSubs = new Subscription_Line_Item__c();
        updateSubs.Id = subId.Id;
        updateSubs.scheduled_Next_Billing_Cycle__c = subId.scheduled_Next_Billing_Cycle__c;
        updateSubs.scheduled_Next_Term_Duration__c = subId.scheduled_Next_Term_Duration__c;
        updateSubs.scheduled_Next_Quantity__c = subId.scheduled_Next_Quantity__c;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator1());
     	ManageRenewal.updateRenewal(JSON.serialize(prd), 2, subId.Id, subId.Account__r.Microsoft_ID__c, subId.SubscriptionId__c, updateSubs, false);
        //System.assertEquals(renewal5[0].label, 'No Change');
        Test.stopTest();
    } 
}