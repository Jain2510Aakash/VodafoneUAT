@isTest
public class BillingInvoicesControllerTest {
     @testSetup
    public static void getSubscriptionListTestSetup(){
        user userRoleId = [Select id,UserRole.Name,UserRoleId from user  LIMIT 1];
        User teamLead = new User(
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
        INSERT teamLead;  
    }        
    

    @isTest
    static void testGetAllInvoices() {
         string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        string  gsRecordTypeAccountID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        User teamLead = [Select id from User where FirstName = 'TestTeamLead' LIMIT 1];
          
        
        
        
         Subscription__c testSubscription1 = new Subscription__c(
            Category__c = 'OnlineService',
            CatalogItemId__c = 'MS-AZR-0145P',
            Quantity__c = 2,
            Billing_Frequency__c = 'Monthly',
            Term_Duration__c = 'P1M'
        ); 
        insert testSubscription1;
       
        Subscription_Line_Item__c sub = new Subscription_Line_Item__c();
        sub.Name ='test';
        sub.Actual_Start_Date__c= Date.today();
        sub.Subscription__c = testSubscription1.id;
        sub.Billing_Frequency__c ='Annual';
        sub.Term_Duration__c='P1Y';
        sub.Quantity__c=1;
        sub.Unit_Price__c=10;
        sub.Billing_Cycle_Start_Date__c = system.today();
        insert sub;
        
           Account acc = new Account(
            Name = 'Test Account',
            Microsoft_ID__c = 'TestMicrosoftID',
            Industry = 'Technology',
            RecordTypeId = gsRecordTypeAccountID
            //Team_Lead__c = teamLead.Id  
        );
        INSERT acc;
        

        Billing_Invoice__c testInvoice = new Billing_Invoice__c(
            Is_Active__c = true,
            Billing_Frequency__c = 'Monthly',
            Term_Duration__c = 'P1M',
            Subscription_Line_Item__c = sub.id,
            Billing_End_Date__c = Date.today(),
            Billing_Start_Date__c = Date.today().addMonths(-1),
            Quantity__c = 5,
            Billing_Price__c = 100.00,
            Account__c = acc.Id
        );
        insert testInvoice;

        
         BillingInvoicesController.getAllInvoices(acc.Id);
        

        
       

        // Test with an invalid accountId
        
        List<Billing_Invoice__c> emptyResultInvoices = BillingInvoicesController.getAllInvoices('InvalidAccountId');
        

        System.assertEquals(0, emptyResultInvoices.size(), 'Expected zero invoices for an invalid account');
    }
}