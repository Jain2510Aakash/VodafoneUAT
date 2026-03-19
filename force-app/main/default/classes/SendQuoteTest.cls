@isTest
public class SendQuoteTest {

     @testSetup
    static void setupTestData(){
        
        Profile pf= [Select Id from profile where Name='System Administrator'];
        
        //UserRole roleId=new UserRole(DeveloperName= 'Team_Leaders_Closers',Name='Test'); 
        UserRole roleId=[select id,name,developername from userrole where developername='Team_Leaders_Closers'];
        //insert roleId; 
        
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
        
    }
    
    @isTest
    static void testSendQuoteToCustomer() {
        
        User user = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'XYZ'];
        User user1 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL'];
        User user2 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL2'];
        // Create test data
        Account testAccount = new Account(Name = 'Test Account', Industry= 'Tourism & Trade', Team_Lead__c = user.Id);
        insert testAccount;

        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            AccountId = testAccount.Id,
            Email = 'test.contact@example.com'
        );
        insert testContact;

        Opportunity testOpportunity = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Requirements Gathering',
            CloseDate = Date.today(),
            Contact__c = testContact.Id,
            AccountId = testAccount.Id,
            Team_Lead__c = user.Id,
            ICT_Sales_Executive__c = user1.Id,
            Line_Manager__c = user2.Id,
           	Industry__c = 'Tourism & Trade'
        );
        insert testOpportunity;

        Quote testQuote = new Quote(
            Name = 'Test Quote',
            OpportunityId = testOpportunity.Id,
            ContactId = testContact.Id,
            Line_Manager__c = user2.Id,
            //Quote_Number__c = 'Q123',
            Status = 'Draft'
        );
        insert testQuote;

        // Instantiate the SendQuote class
        SendQuote.InputVariables inputVariables = new SendQuote.InputVariables();
        inputVariables.currentQuoteId = new List<String>{testQuote.Id };

        // Call the sendQuoteToCustomer method
        Test.startTest();
        SendQuote.sendQuoteToCustomer(new List<SendQuote.InputVariables>{ inputVariables });
        Test.stopTest();

        // Verify that the email was sent
        List<Task> tasks = [SELECT Id, Subject, WhatId FROM Task WHERE WhatId = :testQuote.Id];
        System.assertEquals(1, tasks.size(), 'Email Task should be created');
    }

    // Add more test methods to cover additional scenarios and edge cases

}