/* 
Created By          : 
Created On          : 
@description        : 
Test Class          : This test class covered ProposalReminderLMNotificationBatchTest.

Modification log --
Modified By         : Girikon (Chetan Singh)
Modified On         : Dec 12, 2023
@description        : I have written the all test method.
*/
@isTest
private class ProposalReminderLMNotificationBatchTest {
    
    @testSetup
    static void makeData(){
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
        System.runAs(user1)
        {   
            String accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
            Account a1=new Account(Name='Parent Account',Industry = 'Tourism & Trade' ,Team_Lead__c=user.Id, RecordTypeId = accountRecordTypeId);
            insert a1;
            
            Account a=new Account(Name='test account',Industry = 'Tourism & Trade' ,Team_Lead__c=user.Id, ParentId = a1.Id,
                                  Website = 'www.testvoda.com',Employer_Address__c = '125 Test St',Number_of_Employees__c = 'Individual',
                                  Type = 'Competitor',BillingPostalCode ='202001');
            insert a;

            
            Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', Team_Lead__c = user.Id,
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id, CloseDate=System.today(), AccountId = a.Id
                                              ,Opportunity_Score__c='Low',Requirement_Gathering_Status__c = 'Received');
            insert opp;
           
            Date currentDate = Date.newInstance(2023, 1, 1); // Choose a date as per your test scenario
        		Test.setCurrentPageReference(new PageReference('testPage'));
            Praposal_Request__c testPraposalRequest = new Praposal_Request__c(
                Name = 'Test Proposal Request',
                Opportunity__c = opp.Id,
                Line_Manager__c = User.Id,
                Status__c = 'Sent For Approval',
                Sent_Date__c = currentDate // Set the date to be 3 days ago for testing
            );
            insert testPraposalRequest;
            
            
        }
    }
    
    
    @isTest
    static void testBatchExecution() {
        // Create test data
        List<Praposal_Request__c> reqObjList =[Select Id, Name, Opportunity__c, opportunity__r.Contact__c,Line_Manager__c,Status__c, Sent_Date__c From Praposal_Request__c];
        //Lead ld1 = [Select Id, Team_Lead__c, OwnerId From Lead];
           
        Test.startTest();
        
        // Start the batch job
        ProposalReminderLMNotificationBatch batchInstance = new ProposalReminderLMNotificationBatch();
        Database.executeBatch(batchInstance);
        //ProposalReminderLMNotificationBatch.sendEmail(reqObjList);
        Test.stopTest();
        
        // Verify that the custom logic in the execute method is working as expected
        // Add assertions based on your specific use case
        // For example, you may check if the custom notification or email is sent correctly
        //System.assertNotEquals(null, testPraposalRequest, 'Praposal_Request__c should not be null');
        // System.assertEquals('Feedback Sent', testPraposalRequest.Status__c, 'Status__c should be "Feedback Sent"');
        // Add more assertions based on your specific requirements
    }
}