@isTest
private class FileUploaderClassTest {
    
    
     @testSetup
    static void setupTestData(){
        
        String recordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByDeveloperName().get('Vodafone').getRecordTypeId();
        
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
            String accRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
            Account acc=new Account(Name='Parent Account',Industry = 'Tourism & Trade' ,Team_Lead__c=user.Id, RecordTypeId= accRecordTypeId);
            insert acc;
            
            Account a=new Account(Name='test account',Industry = 'Tourism & Trade' ,Team_Lead__c=user.Id, ParentId = acc.Id,
                                 Website = 'www.testvoda.com',Employer_Address__c = '125 Test St',Number_of_Employees__c = 'Individual',
								Type = 'Competitor',BillingPostalCode ='202001');
            insert a;
            
            Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', Team_Lead__c = user.Id,
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id, CloseDate=System.today(), AccountId = a.Id
                                             ,Opportunity_Score__c='Low',Requirement_Gathering_Status__c = 'Received');
            insert opp;
            
            Task task = new Task(
                Subject = 'Test Task',
                Priority = 'Normal',
                ActivityDate = Date.today(),
                WhatId = opp.Id
            );
            insert task;
        }
        
    }
    
    @isTest
    static void testUploadFile() {
        
        User user = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'XYZ'];
        // Create test data
        Account testAccount = new Account(Name = 'Test Account', Industry='Tourism & Trade', Team_Lead__c= User.Id);
        insert testAccount;

        // Create a test contact
        
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'testcontact@example.com',
            Phone = '123-456-7890',
            RecordTypeId = gsRecordTypeID,
            AccountId = testAccount.Id
        );
        insert testContact; 
        
        Opportunity testOpp = [Select Id from Opportunity where Name='Test Opportunity'];
   

    
        // Test data
        Invoice__c invc = new Invoice__c (Opportunity__c = testopp.Id);
    	insert invc;
        String recordId = invc.Id; // Replace with a valid record Id
        String base64Data = EncodingUtil.base64Encode(Blob.valueOf('Test file content'));
        String filename = 'testFile.txt';

        // Test successful file upload
        Test.startTest();
        String contentDocumentLinkId = FileUploaderClass.uploadFile(recordId, base64Data, filename);
        Test.stopTest();
        System.assertNotEquals(null, contentDocumentLinkId, 'File upload should be successful');
    }

    @isTest
    static void testCheckFileUpload() {
        // Test data
        
        User user1 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'XYZ'];
        // Create test data
        Account testAccount1 = new Account(Name = 'Test Account', Industry='Tourism & Trade', Team_Lead__c= User1.Id);
        insert testAccount1;

        // Create a test contact
        
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        Contact testContact1 = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'testcontact@example.com',
            Phone = '123-456-7890',
            RecordTypeId = gsRecordTypeID,
            AccountId = testAccount1.Id
        );
        insert testContact1; 
        
        Opportunity testOpp1 = [Select Id from Opportunity where Name='Test Opportunity'];

        Invoice__c invc = new Invoice__c (Opportunity__c = testOpp1.Id);
    	insert invc;
        String recordId = invc.Id; // Replace with a valid record Id

        // Test checkFileUpload method
        Test.startTest();
        String result = FileUploaderClass.checkFileUpload(recordId);
        Test.stopTest();
        System.assertEquals('success', result, 'File upload status should be updated');
    }
     @isTest
    static void testcheckFileUploadOrNot() {
        // Test data
        
        User user1 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'XYZ'];
        // Create test data
        Account testAccount1 = new Account(Name = 'Test Account', Industry='Tourism & Trade', Team_Lead__c= User1.Id);
        insert testAccount1;

        // Create a test contact
        
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        Contact testContact1 = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'testcontact@example.com',
            Phone = '123-456-7890',
            RecordTypeId = gsRecordTypeID,
            AccountId = testAccount1.Id
        );
        insert testContact1; 
        
        Opportunity testOpp1 = [Select Id from Opportunity where Name='Test Opportunity'];

        Invoice__c invc = new Invoice__c (Opportunity__c = testOpp1.Id, File_Uploaded__c = false);
    	insert invc;
        String recordId = invc.Id; // Replace with a valid record Id

        // Test checkFileUpload method
        Test.startTest();
        Boolean result = FileUploaderClass.checkFileUploadOrNot(recordId);
        Test.stopTest();
 
    }
}