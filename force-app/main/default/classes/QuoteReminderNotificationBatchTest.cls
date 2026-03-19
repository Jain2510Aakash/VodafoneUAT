/* 
Created By          : 
Created On          : 
@description        : This test class covered QuoteReminderNotificationBatch.

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 08, 2023
@description        : I have written the all test method.
*/
@isTest
private class QuoteReminderNotificationBatchTest 
{
    
    @testSetup
    static void makeData()
    {
        String recordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Vodafone').getRecordTypeId();
        
        Profile pf= [Select Id from profile where Name='System Administrator'];
        
        UserRole roleId=[select id,name,developername from userrole where developername='Team_Leaders_Closers'];
        
        String orgId=UserInfo.getOrganizationId(); 
        String dateString=String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','') ;
        Integer RandomId=Integer.valueOf(Math.rint(Math.random()*1000000)); 
        String uniqueName=orgId+dateString+RandomId; 
        User User = new User(firstname = 'ABC', 
                             lastName = 'XYZ', 
                             email = uniqueName + '@test' + orgId + '.org', 
                             Username = uniqueName + '@test' + orgId + '.org', 
                             EmailEncodingKey = 'ISO-8859-1', 
                             Alias = uniqueName.substring(18, 23), 
                             TimeZoneSidKey = 'America/Los_Angeles', 
                             LocaleSidKey = 'en_US', 
                             LanguageLocaleKey = 'en_US', 
                             ProfileId = pf.Id,
                             UserRoleId = roleId.Id
                            ); 
        
        insert user;
        UserRole roleIdIct =[select id,name,developername from userrole where name='ICT Sales Executives'];
        //insert roleId; 
        
        String orgId1 =UserInfo.getOrganizationId(); 
        String dateString1 =String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','') ;
        Integer RandomId1 =Integer.valueOf(Math.rint(Math.random()*1000000)); 
        String uniqueName1 =orgId+dateString+RandomId; 
        User user1 =new User(firstname = 'XYZ', 
                             lastName = 'RBL', 
                             email = uniqueName + '@test1' + orgId + '.org', 
                             Username = uniqueName + '@test1' + orgId + '.org', 
                             EmailEncodingKey = 'ISO-8859-1', 
                             Alias = uniqueName.substring(18, 23), 
                             TimeZoneSidKey = 'America/Los_Angeles', 
                             LocaleSidKey = 'en_US', 
                             LanguageLocaleKey = 'en_US', 
                             ProfileId = pf.Id,
                             UserRoleId = roleIdIct.Id
                            ); 
        
        insert user1;
        
        UserRole roleIdBDM =[select id,name,developername from userrole where developername='Business_Development_Manager'];
        //insert roleId; 
        
        String orgId2 =UserInfo.getOrganizationId(); 
        String dateString2 =String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','') ;
        Integer RandomId2 =Integer.valueOf(Math.rint(Math.random()*1000000)); 
        String uniqueName2 =orgId+dateString+RandomId; 
        User user2 =new User(firstname = 'XYZ', 
                             lastName = 'RBL2', 
                             email = uniqueName + '@test2' + orgId + '.org', 
                             Username = uniqueName + '@test2' + orgId + '.org', 
                             EmailEncodingKey = 'ISO-8859-1', 
                             Alias = uniqueName.substring(18, 23), 
                             TimeZoneSidKey = 'America/Los_Angeles', 
                             LocaleSidKey = 'en_US', 
                             LanguageLocaleKey = 'en_US', 
                             ProfileId = pf.Id,
                             UserRoleId = roleIdBDM.Id
                            ); 
        
        insert user2; 
        System.runAs(user1) {
            Product2 prod = new Product2(
                Name = '365 Microsoft commercial',
                Family = 'ICT',
                recordTypeId = recordTypeId,
                Unit_Price__c = 1020,
                CatalogItemId__c = '1241431cdwvcwev',
                Supported_Billing_Frequency__c = 'Monthly;Annual;Triennial');
            Insert prod;
            
            Pricebook2 customPricebook = new Pricebook2(
                Name = 'Reseller PB',
                //Account__c = a.Id,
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
            
            String accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
            Account a = new Account(Name='test account',Industry = 'Tourism & Trade', Team_Lead__c=user.Id, RecordTypeId =accountRecordTypeId);
            insert a;
            
            String ConrecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
            Contact con = new Contact(FirstName='Test', LastName='Contact', Email='chetan.singh@girikon.com', RecordTypeId= ConrecordTypeId);
            insert con;
            
            String OpprecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('ICT').getRecordTypeId();
            Opportunity opp = new Opportunity(
                Name='Test Opportunity',
                StageName='Requirements Gathering',
                Industry__c = 'Tourism & Trade',
                Team_Lead__c = user.Id,
                ICT_Sales_Executive__c = user1.Id,
                Line_Manager__c = user2.Id,
                CloseDate=System.today(),
                contact__c=con.id,
                SignOff_File_Uploaded__c = false,
                AccountId = a.Id,
                RecordTypeId = OpprecordTypeId
            );
            insert opp;
            
            // Add product and Pricebook to the particular opportunity using OpportunityLineItem 
            OpportunityLineItem oppLineItem = new OpportunityLineItem();
            oppLineItem.OpportunityId = opp.Id;
            oppLineItem.PricebookEntryId = pbe.Id;
            oppLineItem.UnitPrice = 7000;
            oppLineItem.Quantity = 5;
            insert oppLineItem;      
            
            Date currentDate = Date.newInstance(2023, 1, 1); // Choose a date as per your test scenario
            Test.setCurrentPageReference(new PageReference('testPage'));           
        }
    }
    
    @isTest
    static void testBatchExecution() 
    {
                // Create test data
 		Date currentDate = Date.newInstance(2023, 1, 1);
        Opportunity OpportunityObj = [Select Id,Line_Manager__c,contact__c From Opportunity];
         Quote testQuote = new Quote(
                //RecordTypeId=quoteRecordType;
                Name='test Quate',
                Sent_Date__c = currentDate, // Set the date to be 3 days ago for testing
                Status = 'Presented',
             	ContactId=OpportunityObj.contact__c,
                OpportunityId = OpportunityObj.id,
             	Line_Manager__c=OpportunityObj.Line_Manager__c,
                Pricebook2Id=Test.getStandardPricebookId(),
                ExpirationDate = system.today().addDays(5));
            insert testQuote;
        // Start the batch job
        Test.startTest();
        Database.executeBatch(new QuoteReminderNotificationBatch());
        Test.stopTest();
    }
    
    @isTest
    static void testBatchExecutionNegative() 
    {
        // Create test data
        Opportunity OpportunityObj = [Select Id,Line_Manager__c,contact__c From Opportunity];
        
        Date currentDate = Date.newInstance(2023, 1, 1); // Choose a date as per your test scenario
        Test.setCurrentPageReference(new PageReference('testPage'));
        Quote testQuote = new Quote(
            //RecordTypeId=quoteRecordType;
            Name='test Quate Negative',
            Sent_Date__c = currentDate, // Set the date to be 3 days ago for testing
            Status = 'Needs Review',
            ContactId=OpportunityObj.contact__c,
            OpportunityId = OpportunityObj.id,
            Line_Manager__c=OpportunityObj.Line_Manager__c,
            Pricebook2Id=Test.getStandardPricebookId(),
            ExpirationDate = system.today().addDays(5));
        insert testQuote;
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
        app.setObjectId(testQuote.id);
        Approval.ProcessResult result = Approval.process(app);
        // Start the batch job
        Test.startTest();
        List<Quote> qtList=new List<Quote>();
        qtList.add(testQuote);
        QuoteReminderNotificationBatch obj=new QuoteReminderNotificationBatch();
        obj.sendEmail(qtList);
       // Database.executeBatch(new QuoteReminderNotificationBatch());
        Test.stopTest();
    }
}