/* 
Created By          : 
Created On          : 
@description        : 
Test Class          : This test class covered TrialCustomerReminderNotificationBatch.

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 13, 2023
@description        : I have written the all test method.
*/
@isTest
private class TrialCustomerReminderNotificationBaTest {
    
    @testSetup
    static void setupTestData(){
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
            string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('Authorized Signatory').getRecordTypeId();
            Contact testContact = new Contact(LastName = 'Test Last Name', FirstName = 'Test First Name', Phone = '123-456-7890', 
                                              Email = 'test@girikon.com', AccountId = testAccount.Id,recordtypeid=gsRecordTypeID,MailingCountry='Australia');
            insert testContact;
    
            Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', 
                                              Team_Lead__c = uu.Id,recordTypeId=opportunityRecordType,Nature_of_Enquiry__c  = 'ICT',
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id,
                                              CloseDate=System.today(), AccountId = testAccount.Id);
                                            
			insert opp;
        }
    }

    @isTest
    static void testBatchExecution() {
        // Call test data
        String oppId = [Select Id From Opportunity ].Id;
        String conId = [Select Id From Contact ].Id;

        Trial__c trial = new Trial__c( 
            Opportunity__c = oppId,
            Contact__c = conId,
            Start_Date__c = Date.today().addDays(-5),
            Sent_To_Customer_Date__c = Date.today().addDays(-5),
            Trial_Type__c = 'Initial',
            Number_of_days__c = 12,
            Status__c = 'Sent to Customer'
        );
        insert trial;

        Test.startTest();

        // Start the batch job
        Database.executeBatch(new TrialCustomerReminderNotificationBatch());

        Test.stopTest();

        // Verify that the trial records were processed and emails were sent
        //List<EmailMessage> emails = [SELECT Id FROM EmailMessage WHERE RelatedToId = :trial.Id];
        //System.assertNotEquals(0, emails.size());
    }
}