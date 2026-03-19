@isTest
public class GetSubscriptionBtachTest {
    
    @testSetup
    public static void getSubscriptionListTestSetup(){
        user userRoleId = [Select id,UserRole.Name,UserRoleId from user  LIMIT 1];
        User teamLead2 = new User(
            FirstName = 'TestTeamLead',
            LastName = 'User',
            Email = 'testteamlead@example.com',
            Username = 'testteamlead@example.com',
            Alias = 'TL',
            TimeZoneSidKey = 'GMT',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User'].Id,
            LanguageLocaleKey = 'en_US',
            UserRoleId = userRoleId.UserRoleId
        );
        INSERT teamLead2; 
        
    }
    @isTest
    public static void testBatchProcessing() {
        Test.setMock(HttpCalloutMock.class, new GetSubscriptionLineItemBtachTest.MockHttpResponseGenerator());                
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        string  gsRecordTypeMsCustomerID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        string  gsMsCustomerAccountRTID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();
        
        User teamLead2 = [Select id from User where FirstName = 'TestTeamLead' LIMIT 1];
        
        Account parentAccount = new Account(
            Name = 'Parent Account',
            Industry = 'Technology',
            //Team_Lead__c = teamLead2.Id  
            recordtypeid= gsMsCustomerAccountRTID
        );
        insert parentAccount;
        Account parentAccount2 = new Account(
            Name = 'Parent Account123',
            Industry = 'Technology',
            RecordTypeId = gsMsCustomerAccountRTID
            //Team_Lead__c = teamLead2.Id  
        );
        insert parentAccount2;
        Account acc = new Account(
            Name = 'Test Account',
            Microsoft_ID__c = 'cdf57859-3e0c-4953-b31e-e9c0ad9f3172',
            ParentId = parentAccount.Id,
            Industry = 'Technology',
            RecordTypeId = gsMsCustomerAccountRTID
            //Team_Lead__c = teamLead2.Id  
        );
        INSERT acc;
        Account acc2 = new Account(
            Name = 'Test Account123',
            Microsoft_ID__c = 'cdf57859-3e0c-4953-b31e-e9c0ad9f3172',
            ParentId = parentAccount2.Id,
            Industry = 'Technology',
            RecordTypeId = gsMsCustomerAccountRTID
            //Team_Lead__c = teamLead2.Id  
        );
        INSERT acc2;
        Product2 p = new product2(name='unittest',Term_Duration__c = 'P1Y');
        insert p;	
        Pricebook2 pb = new pricebook2(name='unittest', Account__c = acc.Id);
        insert pb;
        Id pricebookId = Test.getStandardPricebookId();
        insert new PricebookEntry(pricebook2id = pricebookId, product2id = p.id,unitprice=1.0, isActive=true);
        PricebookEntry pbe = new PricebookEntry( pricebook2id=pb.id, product2id=p.id,unitprice=2.0, isActive=true);
        insert pbe;
        Contact contact = new Contact(
            FirstName = 'TestContact',
            LastName = 'User',
            AccountId = acc2.Id,
            MailingCountry = 'Australia',
            MobilePhone = '8723121',
            Email = 'test@gmail.com',
            RecordTypeId = gsRecordTypeMsCustomerID
        );
        INSERT contact;
        Subscription__c subscription = new Subscription__c(
            //Contact__c = contact.Id
            Microsoft_ID__c = 'TestMicrosoftID',
            Account__c = acc.Id
        );
        INSERT subscription;
        Subscription__c subscription1 = new Subscription__c(
            //Contact__c = contact.Id
            Microsoft_ID__c = 'TestMicrosoftID123',
            Account__c = acc2.Id
        );
        INSERT subscription1;
        Subscription_Line_Item__c subLine3 = new Subscription_Line_Item__c();
        subLine3.Subscription__c = subscription1.Id;
        subLine3.SubscriptionId__c = 'SubscriptionId12345';
        subLine3.Account__c = acc2.Id;
        subLine3.Billing_Frequency__c = 'one_time';
        subLine3.Term_Duration__c = 'One Time';
        subLine3.Name = 'Supported Bill123';
        subLine3.Category__c= 'OnlineService';
        subLine3.Actual_Start_Date__c = System.today().addDays(24);
        subLine3.Billing_Cycle_Start_Date__c = System.today().addDays(21);
        subLine3.Billing_Cycle_End_Date__c = System.today().addDays(12);
        subLine3.Auto_Renew__c = true;
        subLine3.Is_Trail__c = true;
        subLine3.Quantity__c = 5;
        subLine3.Unit_Price__c=10;
        //subLine2.Billing_Frequency__c = 'Annual';
        subLine3.Term_Duration__c = 'One Time';
        insert subLine3;
        Subscription_Line_Item__c subLine2 = new Subscription_Line_Item__c();
        subLine2.Subscription__c = subscription.Id;
        subLine2.SubscriptionId__c = 'SubscriptionId123';
        subLine2.Account__c = acc.Id;
        subLine2.Name = 'Supported Bill';
         subLine2.Billing_Frequency__c = 'one_time';
        subLine2.Term_Duration__c = 'One Time';
        subLine2.Category__c= 'software';
        subLine2.Actual_Start_Date__c = System.today()+7;
        subLine2.Billing_Cycle_Start_Date__c = System.today()+6;
        subLine2.Billing_Cycle_End_Date__c = System.today().addDays(13);
        subLine2.Auto_Renew__c = true;
        subLine2.Is_Trail__c = true;
        subLine2.Quantity__c = 2;
        subLine2.Unit_Price__c =10;
        //subLine2.Billing_Frequency__c = 'Annual';
        subLine2.Term_Duration__c = 'One Time';
        insert subLine2;
        
        
        Test.startTest();
        
        GetSubscriptionBtach batchInstance = new GetSubscriptionBtach();
        ID batchInstanceId = Database.executeBatch(batchInstance, 200);
        
        Test.stopTest();
    }
    @isTest
    public static void testBatchProcessing1() {
        Test.setMock(HttpCalloutMock.class, new GetSubscriptionLineItemBtachTest.MockHttpResponseGenerator());
        
        // This is TestSetUpData Or Dummy Data
        
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();                
        string  gsRecordTypeMsCustomerID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        string  gsMsCustomerAccountRTID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();
        
        User teamLead2 = [Select id from User where FirstName = 'TestTeamLead' LIMIT 1];
        
        Account parentAccount = new Account(
            Name = 'Parent Account',
            Industry = 'Technology',
            recordtypeid = gsMsCustomerAccountRTID
            //Team_Lead__c = teamLead2.Id  
        );
        insert parentAccount;
        Account parentAccount2 = new Account(
            Name = 'Parent Account123',
            Industry = 'Technology',
            RecordTypeId = gsMsCustomerAccountRTID
            //Team_Lead__c = teamLead2.Id  
        );
        insert parentAccount2;
        Account acc = new Account(
            Name = 'Test Account',
            Microsoft_ID__c = 'cdf57859-3e0c-4953-b31e-e9c0ad9f3172',
            ParentId = parentAccount.Id,
            Industry = 'Technology',
            RecordTypeId = gsMsCustomerAccountRTID
            //Team_Lead__c = teamLead2.Id  
        );
        INSERT acc;
        Account acc2 = new Account(
            Name = 'Test Account123',
            Microsoft_ID__c = 'cdf57859-3e0c-4953-b31e-e9c0ad9f3172',
            ParentId = parentAccount2.Id,
            Industry = 'Technology',
            RecordTypeId = gsMsCustomerAccountRTID
           // Team_Lead__c = teamLead2.Id  
        );
        INSERT acc2;
        Product2 p = new product2(name='unittest',Term_Duration__c = 'P1Y');
        insert p;	
        Pricebook2 pb = new pricebook2(name='unittest', Account__c = acc.Id);
        insert pb;
        Id pricebookId = Test.getStandardPricebookId();
        insert new PricebookEntry(pricebook2id = pricebookId, product2id = p.id,unitprice=1.0, isActive=true);
        PricebookEntry pbe = new PricebookEntry( pricebook2id=pb.id, product2id=p.id,unitprice=2.0, isActive=true);
        insert pbe;
        Contact contact = new Contact(
            FirstName = 'TestContact',
            LastName = 'User',
            AccountId = acc2.Id,
            MailingCountry = 'Australia',
            MobilePhone = '8723121',
            Email = 'test@gmail.com',
            RecordTypeId = gsRecordTypeMsCustomerID
        );
        INSERT contact;
        Subscription__c subscription = new Subscription__c(
            //Contact__c = contact.Id
            Microsoft_ID__c = 'TestMicrosoftID',
            Account__c = acc.Id
        );
        INSERT subscription;
        Subscription__c subscription1 = new Subscription__c(
            //Contact__c = contact.Id
            Microsoft_ID__c = 'TestMicrosoftID123',
            Account__c = acc2.Id
        );
        INSERT subscription1;
        Subscription_Line_Item__c subLine3 = new Subscription_Line_Item__c();
        subLine3.Subscription__c = subscription1.Id;
        subLine3.SubscriptionId__c = '2d3958bb-754b-4f79-c10b-f3400046a91c';
        subLine3.Account__c = acc2.Id;
        subLine3.Name = 'Supported Bill123';
        subLine3.Category__c= 'OnlineService';
        subLine3.Actual_Start_Date__c = System.today().addDays(24);
        subLine3.Billing_Cycle_Start_Date__c = System.today().addDays(21);
        subLine3.Billing_Cycle_End_Date__c = System.today().addDays(12);
        subLine3.Auto_Renew__c = true;
        subLine3.Is_Trail__c = true;
        subLine3.Quantity__c = 5;
        subLine3.Billing_Frequency__c = 'one_time';
        subLine3.Term_Duration__c = 'One Time';
        insert subLine3;
        Subscription_Line_Item__c subLine2 = new Subscription_Line_Item__c();
        subLine2.Subscription__c = subscription.Id;
        subLine2.SubscriptionId__c = 'SubscriptionId123';
        subLine2.Account__c = acc.Id;
        subLine2.Name = 'Supported Bill';
        subLine2.Category__c= 'software';
        subLine2.Actual_Start_Date__c = System.today()+7;
        subLine2.Billing_Cycle_Start_Date__c = System.today()+6;
        subLine2.Billing_Cycle_End_Date__c = System.today().addDays(13);
        subLine2.Auto_Renew__c = true;
        subLine2.Is_Trail__c = true;
        subLine2.Quantity__c = 2;
        subLine2.Billing_Frequency__c = 'one_time';
        subLine2.Term_Duration__c = 'One Time';
        insert subLine2;
        
        
        Test.startTest();        
        GetSubscriptionBtach batchInstance = new GetSubscriptionBtach();
        ID batchInstanceId = Database.executeBatch(batchInstance, 200);                
        Test.stopTest();
    }
}