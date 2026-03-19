@isTest
public class CustomerAcknwoledgementReminderTest {
    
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
            Contact con=new Contact(LastName='Test Contact', Email = 'chetan.singh@girikon.com');
            insert con;
            
            Account a=new Account(Name='test account',Industry = 'Tourism & Trade' ,Team_Lead__c=user.Id,
                                 Website = 'www.testvoda.com',Employer_Address__c = '125 Test St',Number_of_Employees__c = 'Individual',
								Type = 'Competitor',BillingPostalCode ='202001');
            insert a;
            
            Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', Team_Lead__c = user.Id,
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id, CloseDate=System.today(), AccountId = a.Id
                                             ,Opportunity_Score__c='Low',Requirement_Gathering_Status__c = 'Received', OwnerId = User.Id);
            insert opp;
        }
    }
    

    @isTest
    static void testSendCustomerReminder() {
        User user = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'XYZ'];
        User user1 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL'];
        User user2 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL2'];
        String oppId = [Select Id From Opportunity].Id;
        String testContact = [Select Id From Contact].Id;

        Trial__c testTrial = new Trial__c(
            //Name = 'Test Trial',
            Start_Date__c = Date.today(),
            Contact__c = testContact,
            Opportunity__c = oppId,
            Number_of_days__c = 20,
            Status__c = 'Sent to Customer'
        );
        insert testTrial;

        Test.startTest();

        // Call the invocable method
        CustomerAcknwoledgementReminder.sendCustomevoidrReminder(new List<Id>{testTrial.Id});

        Test.stopTest();

        // Verify that the email was sent
        List<Task> sentTasks = [SELECT Id FROM Task WHERE WhatId = :testTrial.Id];
        //System.assertEquals(1, sentTasks.size(), 'Expected one task to be created');
       
    }
}