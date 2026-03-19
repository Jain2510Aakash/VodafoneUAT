@IsTest
private class TrialReminderNotificationBatchTest {
    
    @testSetup
    static void setupTestData()
    {
        String recordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Vodafone').getRecordTypeId();
        String quoteRecordType = Schema.SObjectType.Quote.getRecordTypeInfosByName().get('ICT').getRecordTypeId();
        String opportunityRecordType = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('ICT').getRecordTypeId();
        
        Profile pf= [Select Id from profile where Name='System Administrator'];
        //UserRole roleId=new UserRole(DeveloperName= 'Team_Leaders_Closers',Name='Test'); 
        UserRole roleId=[select id,name,developername from userrole where developername='Team_Leaders_Closers'];
        //insert roleId; 
        
        String orgId=UserInfo.getOrganizationId(); 
        String dateString=String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','') ;
        Integer RandomId=Integer.valueOf(Math.rint(Math.random()*1000000)); 
        String uniqueName=orgId+dateString+RandomId; 
        User uu=new User(firstname = 'ABC', 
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
        
        insert uu;
        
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
        
        System.runAs(uu)
        {
            Account testAccount = new Account(Name = 'Test Account',Industry= 'Communications, ISPs & Tech', BillingCity = 'South Melbourne', 
                                              BillingStreet = '322-326 Coventry St', BillingState = 'Victoria', BillingPostalCode = '3205', 
                                              BillingCountry = 'Australia', Team_Lead__c = uu.Id);
            insert testAccount;
            string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('Customer').getRecordTypeId();
            Contact testContact = new Contact(LastName = 'Test Last Name', FirstName = 'Test First Name', Phone = '123-456-7890', 
                                              Email = 'test@girikon.com', AccountId = testAccount.Id,recordtypeid=gsRecordTypeID,MailingCountry='Australia');
            insert testContact;
            
            Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', 
                                              Team_Lead__c = uu.Id,recordTypeId=opportunityRecordType,Nature_of_Enquiry__c  = 'ICT',
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id,
                                              CloseDate=System.today(), AccountId = testAccount.Id, contact__c= testContact.Id);
            
            insert opp;
            
            Trial__c trial = new Trial__c( 
                Opportunity__c = opp.Id,
                Contact__c =  testContact.Id,   
                Start_Date__c = Date.today().addDays(-5),
                Sent_Date__c = Date.today().addDays(-3),
                Trial_Type__c = 'Initial',
                Number_of_days__c = 10,
                Status__c = 'Sent for Approval to HOD'
            );
            insert trial;
            
            /*

Approval.ProcessSubmitRequest req1 = 
new Approval.ProcessSubmitRequest();
req1.setComments('Submitting request for approval.');
req1.setObjectId(trial.id);
req1.setSubmitterId(user1.Id); 
req1.setProcessDefinitionNameOrId('Approval_Process_For_Trial');
req1.setSkipEntryCriteria(true);
Approval.ProcessResult result = Approval.process(req1);
*/
            
        }
    }
    
    
    @isTest
    static void testBatchExecution() 
    {
        String oppId = [Select Id From Opportunity].Id;
        String conId = [Select Id From Contact].Id;        
        Date currentDate = Date.newInstance(2023, 1, 1); // Choose a date as per your test scenario
        Test.setCurrentPageReference(new PageReference('testPage'));
        Trial__c trial = new Trial__c( 
            Opportunity__c = oppId,
            Contact__c =  conId,   
            Start_Date__c = Date.today().addDays(-5),
            Sent_Date__c = Date.today().addDays(-3),
            Trial_Type__c = 'Initial',
            Number_of_days__c = 10,
            Status__c = 'Sent for Approval to HOD'
        );
        insert trial;
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
        app.setObjectId(trial.id);
        Approval.ProcessResult result = Approval.process(app);
        Test.startTest();
        Database.executeBatch(new TrialReminderNotificationBatch());        
        Test.stopTest();        
    }
    @isTest
    static void testBatchExecutionNegative() 
    {
        // Create test data
        String oppId = [Select Id From Opportunity].Id;
        String conId = [Select Id From Contact].Id;        
        Date currentDate = Date.newInstance(2023, 1, 1); // Choose a date as per your test scenario
        Test.setCurrentPageReference(new PageReference('testPage'));
        Trial__c trial = new Trial__c( 
            Opportunity__c = oppId,
            Contact__c =  conId,   
            Start_Date__c = Date.today().addDays(-5),
            Sent_Date__c = Date.today().addDays(-3),
            Trial_Type__c = 'Initial',
            Number_of_days__c = 10,
            Status__c = 'Sent for Approval to HOD'
        );
        insert trial;
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
        app.setObjectId(trial.id);
        Approval.ProcessResult result = Approval.process(app);
        // Start the batch job
        Test.startTest();
        List<Trial__c> qtList=new List<Trial__c>();
        qtList.add(trial);
        TrialReminderNotificationBatch obj=new TrialReminderNotificationBatch();
        obj.sendMailToApprover(qtList);
       // Database.executeBatch(new QuoteReminderNotificationBatch());
        Test.stopTest();
    }
}