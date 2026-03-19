@istest
public class SubscriptionLineItemHandlerTest {
    @TestSetUp
    static void makeData(){
        String recordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
        String accountResellerRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();
        String contactRecordTypeID = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
        List<Subscription_Line_Item__c> subsList = new List<Subscription_Line_Item__c>();
        
        Account acc=new Account();
        acc.Name = 'Test Reseller';
        acc.Microsoft_ID__c = '820b5b9a-2e71-4d8d-b7eb-3a6a2d7a612c';
        acc.RecordTypeId = accountResellerRecordTypeID;
        acc.BillingCountryCode = 'AU';
        insert acc;
        
        
        
        Subscription__c sub=new Subscription__c();
        sub.Account__c =acc.Id;
        Insert sub;
        
        Subscription_Line_Item__c subLine = new Subscription_Line_Item__c();
        subLine.Subscription__c = sub.Id;
        subLine.Account__c = acc.Id;
        subLine.Name = 'Test Subs';
        subLine.Category__c= 'OnlineService';
        subLine.SubscriptionId__c = '037e30ef-f375-443b5-c739-31493f83fec';
        subLine.CatalogItemId__c = 'CFQ7TTC0LFDZ:0001:CFQ7TTC13JWF';
        subLine.CatalogItemId_AU__c = 'CFQ7TTC0LFDZ:0001:CFQ7TTC13JT1';
        subLine.Actual_Start_Date__c = System.today();
        subLine.Billing_Cycle_Start_Date__c = System.today();
        subLine.Billing_Cycle_End_Date__c = System.today().addDays(12);
        subLine.Auto_Renew__c = true;
        subLine.Quantity__c = 1;
        subLine.Billing_Frequency__c = 'Monthly';
        subLine.Term_Duration__c = 'P1M';
        subLine.scheduled_Next_Billing_Cycle__c = 'Monthly';
        subLine.scheduled_Next_End_Date__c = System.today().addDays(30);
        subLine.scheduled_Next_Quantity__c = 2;
        subLine.Unit_Price__c =10;
        subLine.scheduled_Next_Term_Duration__c = 'P1Y';
        
        subsList.add(subLine);
        
        if(!subsList.isEmpty())
        {
            Insert subsList;
        } 
        Billing_Invoice__c testInvoice = new Billing_Invoice__c(
            Is_Active__c = true,
            Billing_Frequency__c = 'Monthly',
            Term_Duration__c = 'P1M',
            Subscription_Line_Item__c = subLine.id,
            Billing_End_Date__c = Date.today()+10,
            Billing_Start_Date__c = Date.today().addMonths(-1),
            Quantity__c = 5,
            Billing_Price__c = 100.00,
            Account__c = acc.Id
        );
        insert testInvoice;

        // second scenerio
        Subscription_Line_Item__c subLine2 = new Subscription_Line_Item__c();
        subLine2.Subscription__c = sub.Id;
        subLine2.Account__c = acc.Id;
        subLine2.Name = 'Supported Bill';
        subLine2.Category__c= 'software';
        subLine2.Actual_Start_Date__c = System.today();
        subLine2.Billing_Cycle_Start_Date__c = System.today();
        subLine2.Billing_Cycle_End_Date__c = System.today().addDays(12);
        subLine2.Auto_Renew__c = true;
        subLine2.Is_Trail__c = true;
        subLine2.Quantity__c = 2;
        subLine2.Billing_Frequency__c = 'one_time';
        subLine2.Term_Duration__c = 'One Time';
        subLine2.Unit_Price__c = 10;
        insert subLine2;
      /*  Subscription_Line_Item__c subLine3 = new Subscription_Line_Item__c();
        subLine3.Subscription__c = sub.Id;
        subLine3.Account__c = acc.Id;
        subLine3.Name = 'Supported Bill';
        subLine3.Actual_Start_Date__c = System.today();
        subLine3.Billing_Cycle_Start_Date__c = System.today();
        subLine3.Billing_Cycle_End_Date__c = System.today().addDays(12);
        subLine3.Auto_Renew__c = true;
        subLine3.Is_Trail__c = true;
        subLine3.Quantity__c = 2;
        //subLine2.Billing_Frequency__c = 'one_time';
        subLine3.Term_Duration__c = 'One Time';
        insert subLine3;*/
        
        // negative
        //Negative test data
        Subscription_Line_Item__c subLine1 = new Subscription_Line_Item__c();
        subLine1.Subscription__c = sub.Id;
        subLine1.Account__c = acc.Id;
        subLine1.Name = 'Negative Test';
        subLine1.Actual_Start_Date__c = System.today();
        subLine1.Billing_Cycle_Start_Date__c = System.today();
        subLine1.Billing_Cycle_End_Date__c = System.today().addDays(12);
        subLine1.Auto_Renew__c = true;
        subLine1.Is_Trail__c = true;
        subLine1.Quantity__c = 2;
        subLine1.Billing_Frequency__c = 'Monthly';
        subLine1.Term_Duration__c = 'P1Y';
         subLine1.Unit_Price__c = 10;
        insert subLine1;
        
        //Negative test data
        Subscription_Line_Item__c subLine4 = new Subscription_Line_Item__c();
        subLine4.Subscription__c = sub.Id;
        subLine4.Account__c = acc.Id;
        subLine4.Name = 'Negative Test2';
        subLine4.Actual_Start_Date__c = System.today();
        subLine4.Billing_Cycle_Start_Date__c = System.today();
        subLine4.Billing_Cycle_End_Date__c = System.today().addDays(12);
        subLine4.Auto_Renew__c = true;
        subLine4.Is_Trail__c = true;
        subLine4.Quantity__c = 2;
        subLine4.Billing_Frequency__c = 'Monthly';
        subLine4.Term_Duration__c = 'P3Y';
         subLine4.Unit_Price__c = 10;
        insert subLine4;
        Subscription_Line_Item__c subLine5 = new Subscription_Line_Item__c();
        subLine5.Subscription__c = sub.Id;
        subLine5.Account__c = acc.Id;
        subLine5.Name = 'Negative Test3';
        subLine5.Actual_Start_Date__c = System.today();
        subLine5.Billing_Cycle_Start_Date__c = System.today();
        subLine5.Billing_Cycle_End_Date__c = System.today().addDays(12);
        subLine5.Auto_Renew__c = true;
        subLine5.Is_Trail__c = true;
        subLine5.Quantity__c = 2;
        subLine5.Billing_Frequency__c = 'Annual';
         subLine5.Unit_Price__c = 10;
        subLine5.Term_Duration__c = 'P3Y';
        insert subLine5;
         Subscription_Line_Item__c subLine7 = new Subscription_Line_Item__c();
        subLine7.Subscription__c = sub.Id;
        subLine7.Account__c = acc.Id;
        subLine7.Name = 'Negative Test5';
        subLine7.Actual_Start_Date__c = System.today();
        subLine7.Billing_Cycle_Start_Date__c = System.today();
        subLine7.Billing_Cycle_End_Date__c = System.today().addDays(12);
        subLine7.Auto_Renew__c = true;
        subLine7.Is_Trail__c = true;
        subLine7.Quantity__c = 2;
        subLine7.Billing_Frequency__c = 'Annual';
         subLine7.Unit_Price__c = 10;
        subLine7.Term_Duration__c = 'P1Y';
        insert subLine7;
        Subscription_Line_Item__c subLine6 = new Subscription_Line_Item__c();
        subLine6.Subscription__c = sub.Id;
        subLine6.Account__c = acc.Id;
        subLine6.Name = 'Negative Test4';
        subLine6.Actual_Start_Date__c = System.today();
        subLine6.Billing_Cycle_Start_Date__c = System.today();
        subLine6.Billing_Cycle_End_Date__c = System.today().addDays(12);
        subLine6.Auto_Renew__c = true;
        subLine6.Is_Trail__c = true;
        subLine6.Quantity__c = 2;
        subLine6.Unit_Price__c = 10;
        subLine6.Billing_Frequency__c = 'Triennial';
        subLine6.Term_Duration__c = 'P3Y';
        insert subLine6;
    }
    @isTest
    public static void testonAfterInsert(){
        List<Subscription_Line_Item__c> subId = [Select Id,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Term_Duration__c From Subscription_Line_Item__c Where  Name IN ('Test Subs', 'Supported Bill')];
        List<Subscription_Line_Item__c> subIdlst2 = [Select Id,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Billing_Cycle_Start_Date__c,Billing_Cycle_End_Date__c,Unit_Price__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Supported Bill'];
        List<Subscription_Line_Item__c> subIdlst3 = [Select Id,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Billing_Cycle_Start_Date__c,Billing_Cycle_End_Date__c,Unit_Price__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Negative Test'];
        List<Subscription_Line_Item__c> subIdlst4 = [Select Id,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Billing_Cycle_Start_Date__c,Billing_Cycle_End_Date__c,Unit_Price__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Negative Test2'];
        List<Subscription_Line_Item__c> subIdlst5 = [Select Id,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Billing_Cycle_Start_Date__c,Billing_Cycle_End_Date__c,Unit_Price__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Negative Test3'];
        List<Subscription_Line_Item__c> subIdlst6 = [Select Id,Quantity__c,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Billing_Frequency__c,Billing_Cycle_Start_Date__c,Billing_Cycle_End_Date__c,Unit_Price__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Negative Test4'];
        List<Subscription_Line_Item__c> subIdlst7 = [Select Id,Quantity__c,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Billing_Frequency__c,Billing_Cycle_Start_Date__c,Billing_Cycle_End_Date__c,Unit_Price__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Negative Test5'];
        subIdlst7[0].Quantity__c=3;
         subIdlst7[0].Term_Duration__c = 'P1Y';  subIdlst7[0].Billing_Frequency__c = 'Monthly';
        update subIdlst7;
        subIdlst6[0].Quantity__c=3;
        subIdlst6[0].Term_Duration__c = 'P3Y';  subIdlst6[0].Billing_Frequency__c = 'Monthly';
        update subIdlst6;
        subId[0].Quantity__c=3;
        subId[0].Term_Duration__c = 'P1Y';  subId[0].Billing_Frequency__c = 'Annual'; 
        update subId;
        subIdlst2[0].Quantity__c=3;
        
        update subIdlst2;
        subIdlst3[0].Quantity__c=3;
        subIdlst3[0].Term_Duration__c = 'P3Y';  subIdlst3[0].Billing_Frequency__c = 'Annual';
        update subIdlst3;
        subIdlst4[0].Quantity__c=3;
        subIdlst4[0].Term_Duration__c = 'P3Y';  subIdlst4[0].Billing_Frequency__c = 'Annual';
        update subIdlst4;
        subIdlst4[0].Term_Duration__c = 'P3Y';  subIdlst4[0].Billing_Frequency__c = 'Triennial';
        update subIdlst4;
        subIdlst5[0].Quantity__c=3;
        subIdlst5[0].Term_Duration__c = 'P3Y';  subIdlst5[0].Billing_Frequency__c = 'Monthly';
        update subIdlst5;
        //SubscriptionLineItemHandler.onAfterInsert(subId);
        SubscriptionLineItemHandler.createBillingInvoice(subIdlst2);
        SubscriptionLineItemHandler.createBillingInvoice(subIdlst3);
        SubscriptionLineItemHandler.createBillingInvoice(subIdlst4);
 SubscriptionLineItemHandler.createBillingInvoice(subIdlst5);
 SubscriptionLineItemHandler.createBillingInvoice(subIdlst6);        
    }
    @isTest
    public static void onDateChangeTest(){
        List<Subscription_Line_Item__c> subIdlst4 = [Select Id,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Billing_Cycle_Start_Date__c,Billing_Cycle_End_Date__c,Unit_Price__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Negative Test2'];	
        subIdlst4[0].Term_Duration__c = 'One Time';
        
        SubscriptionLineItemHandler.onDateChange(subIdlst4[0],'new');        
        subIdlst4[0].Term_Duration__c = 'P1M';
        subIdlst4[0].Billing_Frequency__c = 'Monthly';
        
        SubscriptionLineItemHandler.onDateChange(subIdlst4[0],'old');        
        subIdlst4[0].Term_Duration__c = 'P1Y';
        
        SubscriptionLineItemHandler.onDateChange(subIdlst4[0],'new');        
        subIdlst4[0].Billing_Frequency__c = 'Annual';
        
        SubscriptionLineItemHandler.onDateChange(subIdlst4[0],'old');    
        subIdlst4[0].Term_Duration__c = 'P3Y';
        subIdlst4[0].Billing_Frequency__c = 'Monthly';
        
        SubscriptionLineItemHandler.onDateChange(subIdlst4[0],'new');    
        subIdlst4[0].Billing_Frequency__c = 'Annual';
        SubscriptionLineItemHandler.onDateChange(subIdlst4[0],'old');    
    }
    @isTest
    public static void onBeforeUpdateTest(){
        Subscription_Line_Item__c subIdlst2 = [Select Id,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Billing_Cycle_Start_Date__c,Billing_Cycle_End_Date__c,Unit_Price__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Supported Bill'];
	
        Map<Id,Subscription_Line_Item__c> newMap = new Map<Id,Subscription_Line_Item__c>();
        Map<Id,Subscription_Line_Item__c> oldMap = new Map<Id,Subscription_Line_Item__c>();
        newMap.put(subIdlst2.Id,subIdlst2);
        subIdlst2.Billing_Cycle_Start_Date__c = System.today() + 10;
        subIdlst2.Quantity__c = 67;
        subIdlst2.Term_Duration__c = 'P1Y';        
        update subIdlst2;
        oldMap.put(subIdlst2.Id,subIdlst2);
        SubscriptionLineItemHandler.onBeforeUpdate(newMap,oldMap); 
    }
    @isTest
    public static void onTermBillingChangeTest(){
        Subscription_Line_Item__c subIdlst2 = [Select Id,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Billing_Cycle_Start_Date__c,Billing_Cycle_End_Date__c,Unit_Price__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Supported Bill'];
        Map<String, List<Billing_Invoice__c>> mapInvoices = new Map<String, List<Billing_Invoice__c>>();
        List<Billing_Invoice__c> bill_List = [select id,Is_Active__c,Billing_Frequency__c,Term_Duration__c,Subscription_Line_Item__c,Billing_End_Date__c,Billing_Start_Date__c,Quantity__c,Billing_Price__c from Billing_Invoice__c];
        Map<Id,Subscription_Line_Item__c> newMap = new Map<Id,Subscription_Line_Item__c>();
        Map<Id,Subscription_Line_Item__c> oldMap = new Map<Id,Subscription_Line_Item__c>();
        
        //update subIdlst2;
        newMap.put(subIdlst2.Id,subIdlst2);
        subIdlst2.Billing_Cycle_Start_Date__c = System.today() + 10;
        subIdlst2.Quantity__c = 67;
        subIdlst2.Billing_Frequency__c = 'Monthly';
        subIdlst2.Term_Duration__c = 'P1M';    
        String key = bill_List[0].Term_Duration__c +'-'+ bill_List[0].Billing_Frequency__c+'-'+bill_List[0].Subscription_Line_Item__c;                
        update subIdlst2;
        oldMap.put(subIdlst2.Id,subIdlst2);
        Subscription_Line_Item__c sub3 = new Subscription_Line_Item__c();
        sub3.Id = subIdlst2.Id;
       	sub3.Term_Duration__c = 'P1Y';
        sub3.Billing_Frequency__c = 'Monthly';
        sub3.Billing_Cycle_Start_Date__c = System.today()+12;
        SubscriptionLineItemHandler.onTermBillingChange(sub3,mapInvoices,oldMap); 
        
        subIdlst2.Billing_Frequency__c = 'Monthly';
        subIdlst2.Term_Duration__c = 'P1Y';
        sub3.Term_Duration__c = 'P1M';
        sub3.Billing_Frequency__c = 'Monthly';
        SubscriptionLineItemHandler.onTermBillingChange(sub3,mapInvoices,oldMap); 
        
        subIdlst2.Billing_Frequency__c = 'Monthly';
        subIdlst2.Term_Duration__c = 'P3Y';
        sub3.Term_Duration__c = 'P1M';
        sub3.Billing_Frequency__c = 'Monthly';
        SubscriptionLineItemHandler.onTermBillingChange(sub3,mapInvoices,oldMap);

    }        
    @isTest
    public static void onTermDurationChangeTest(){
        Subscription_Line_Item__c subIdlst2 = [Select Id,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Billing_Cycle_Start_Date__c,Billing_Cycle_End_Date__c,Unit_Price__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Supported Bill'];
        Map<String, List<Billing_Invoice__c>> mapInvoices = new Map<String, List<Billing_Invoice__c>>();
        List<Billing_Invoice__c> bill_List = [select id,Is_Active__c,Billing_Frequency__c,Term_Duration__c,Subscription_Line_Item__c,Billing_End_Date__c,Billing_Start_Date__c,Quantity__c,Billing_Price__c from Billing_Invoice__c];
        Map<Id,Subscription_Line_Item__c> newMap = new Map<Id,Subscription_Line_Item__c>();
        Map<Id,Subscription_Line_Item__c> oldMap = new Map<Id,Subscription_Line_Item__c>();        
        //update subIdlst2;
        newMap.put(subIdlst2.Id,subIdlst2);
        subIdlst2.Billing_Cycle_Start_Date__c = System.today() + 10;
        subIdlst2.Quantity__c = 67;
        subIdlst2.Billing_Frequency__c = 'Monthly';
        subIdlst2.Term_Duration__c = 'P1M';    
        String key = bill_List[0].Term_Duration__c +'-'+ bill_List[0].Billing_Frequency__c+'-'+bill_List[0].Subscription_Line_Item__c;
        mapInvoices.put(key,bill_List);
        update subIdlst2;
        oldMap.put(subIdlst2.Id,subIdlst2);
        Subscription_Line_Item__c sub3 = new Subscription_Line_Item__c();
        sub3.Id = subIdlst2.Id;
       	sub3.Term_Duration__c = 'P1Y';
        sub3.Billing_Frequency__c = 'Monthly';
        sub3.Billing_Cycle_Start_Date__c = System.today()+12;
        SubscriptionLineItemHandler.onTermDurationChange(sub3,mapInvoices,oldMap); 
        
        subIdlst2.Billing_Frequency__c = 'Monthly';
        subIdlst2.Term_Duration__c = 'P1Y';
        sub3.Term_Duration__c = 'P1M';
        sub3.Billing_Frequency__c = 'Monthly';
        SubscriptionLineItemHandler.onTermDurationChange(sub3,mapInvoices,oldMap); 
        
        subIdlst2.Billing_Frequency__c = 'Monthly';
        subIdlst2.Term_Duration__c = 'P3Y';
        sub3.Term_Duration__c = 'P1M';
        sub3.Billing_Frequency__c = 'Monthly';
        SubscriptionLineItemHandler.onTermDurationChange(sub3,mapInvoices,oldMap);

    }
   
     @isTest
    public static void onBillingFreqChangeTest(){
        Subscription_Line_Item__c subIdlst2 = [Select Id,Name,scheduled_Next_Term_Duration__c,Category__c,scheduled_Next_Quantity__c,scheduled_Next_End_Date__c,scheduled_Next_Billing_Cycle__c,SubscriptionId__c,CatalogItemId_AU__c,CatalogItemId__c,Account__r.Microsoft_ID__c,Auto_Renew__c,Quantity__c,Billing_Frequency__c,Billing_Cycle_Start_Date__c,Billing_Cycle_End_Date__c,Unit_Price__c,Term_Duration__c From Subscription_Line_Item__c Where Name =: 'Supported Bill'];
        Map<String, List<Billing_Invoice__c>> mapInvoices = new Map<String, List<Billing_Invoice__c>>();
        List<Billing_Invoice__c> bill_List = [select id,Is_Active__c,Billing_Frequency__c,Term_Duration__c,Subscription_Line_Item__c,Billing_End_Date__c,Billing_Start_Date__c,Quantity__c,Billing_Price__c from Billing_Invoice__c];
        Map<Id,Subscription_Line_Item__c> newMap = new Map<Id,Subscription_Line_Item__c>();
        Map<Id,Subscription_Line_Item__c> oldMap = new Map<Id,Subscription_Line_Item__c>();        
        //update subIdlst2;
        newMap.put(subIdlst2.Id,subIdlst2);
        subIdlst2.Billing_Cycle_Start_Date__c = System.today() + 10;
        subIdlst2.Quantity__c = 67;
        subIdlst2.Billing_Frequency__c = 'Monthly';
        subIdlst2.Term_Duration__c = 'P1M';            
        update subIdlst2;
        oldMap.put(subIdlst2.Id,subIdlst2);
        Subscription_Line_Item__c sub3 = new Subscription_Line_Item__c();
        sub3.Id = subIdlst2.Id;
       	sub3.Term_Duration__c = 'P1Y';
        sub3.Billing_Frequency__c = 'Annual';
        sub3.Billing_Cycle_Start_Date__c = System.today()+12;
        String oldKey = subIdlst2.Term_Duration__c+'-'+subIdlst2.Billing_Frequency__c+'-'+sub3.Id;
       // mapInvoices.put(oldKey,bill_List);
        //SubscriptionLineItemHandler.onBillingFreqChange(sub3,mapInvoices,oldMap); 
        
        subIdlst2.Billing_Frequency__c = 'Monthly';
        subIdlst2.Term_Duration__c = 'P1Y';
        sub3.Term_Duration__c = 'P1M';
        sub3.Billing_Frequency__c = 'Monthly';
        SubscriptionLineItemHandler.onBillingFreqChange(sub3,mapInvoices,oldMap); 
        
        subIdlst2.Billing_Frequency__c = 'Monthly';
        subIdlst2.Term_Duration__c = 'P3Y';
        sub3.Term_Duration__c = 'P1M';
        sub3.Billing_Frequency__c = 'Monthly';
        SubscriptionLineItemHandler.onBillingFreqChange(sub3,mapInvoices,oldMap);

    }
    @istest
    public static void updateOldRecorDTest(){
        List<Billing_Invoice__c> bill_List = [select id,Is_Active__c,Billing_Frequency__c,Term_Duration__c,Subscription_Line_Item__c,Billing_End_Date__c,Billing_Start_Date__c,Quantity__c,Billing_Price__c from Billing_Invoice__c];
        SubscriptionLineItemHandler.updateOldRecorD(bill_List[0],true,3.0,2.0);
        
        bill_List[0].Term_Duration__c = 'P1M';
        bill_List[0].Billing_Frequency__c = 'Monthly';
        SubscriptionLineItemHandler.updateOldRecorD(bill_List[0],true,3.0,2.0);
        bill_List[0].Term_Duration__c = 'P1Y';
        bill_List[0].Billing_Frequency__c = 'Monthly';
        SubscriptionLineItemHandler.updateOldRecorD(bill_List[0],true,3.0,2.0);
        bill_List[0].Term_Duration__c = 'P1Y';
        bill_List[0].Billing_Frequency__c = 'Annual';
        SubscriptionLineItemHandler.updateOldRecorD(bill_List[0],true,3.0,2.0);
        bill_List[0].Term_Duration__c = 'P3Y';
        bill_List[0].Billing_Frequency__c = 'Annual';
        SubscriptionLineItemHandler.updateOldRecorD(bill_List[0],true,3.0,2.0);
             bill_List[0].Term_Duration__c = 'P3Y';
        bill_List[0].Billing_Frequency__c = 'Triennial';
        SubscriptionLineItemHandler.updateOldRecorD(bill_List[0],true,3.0,2.0);
    }
}