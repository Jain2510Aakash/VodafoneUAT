/*
Created By          : 
Created On          : 
@description        : 

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 06, 2023
@descrption         : This test class covered JOBSheetDetails.
*/
@isTest
private class JOBSheetDetailsTest {
    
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
    static void testGetPersonalDetails() {
        
        User user = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'XYZ'];
        User user1 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL'];
        User user2 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL2'];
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
        
		Opportunity testOpp = new Opportunity(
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
        insert testOpp;

        // Create a test Trial record
        Trial__c testTrial = new Trial__c(Service_Description__c = 'Test Service Description', Start_Date__c= date.Today(), Contact__c= testContact.Id, Opportunity__c= testOpp.Id,Number_of_days__c =10 );
        insert testTrial;
        Test.startTest();
        // Call the method to test
        JOBSheetDetails.wrapperDetail result = JOBSheetDetails.getPersonalDetails(testTrial.Id);	
        // Verify the result
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(testTrial.Id, result.trialObj.Id, 'Trial Id should match');
        
        //JOBSheetDetails.saveRecord(new List<>assestList, contactList, trialObj, trlDtlList, deleteableList)
        Test.StopTest();
    }
    
    @isTest
    static void testSaveRecord() {
        
                
        User user = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'XYZ'];
        User user1 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL'];
        User user2 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL2'];
        // Create test data
        
        Account testAccount = new Account(Name = 'Test Account', Industry='Tourism & Trade', Team_Lead__c= user.Id);
        insert testAccount;
        
        // Create a test contact
        
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        Contact testContact1 = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'testcontact@example.com',
            Phone = '123-456-7890',
            RecordTypeId = gsRecordTypeID,
            AccountId = testAccount.Id
        );
        insert testContact1; 
        
        Opportunity testOpp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Requirements Gathering',
            CloseDate = Date.today(),
            Contact__c = testContact1.Id,
            AccountId = testAccount.Id,
            Team_Lead__c = user.Id,
            ICT_Sales_Executive__c = user1.Id,
            Line_Manager__c = user2.Id,
            Industry__c = 'Tourism & Trade'
        );
        insert testOpp;
        Trial__c testTrial = new Trial__c(
            Service_Description__c = 'Test Service Description',
            Opportunity__c = testOpp.Id,
            Contact__c = testContact1.Id,
            Number_of_days__c =10,
            Start_Date__c = Date.today()
        );
        insert testTrial;
        
        Trial_Detail__c trialDetail = new Trial_Detail__c();
        trialDetail.Name ='test trail';
        trialDetail.Trial__c = testTrial.Id;
        insert trialDetail;
        
        Account testAcc = new Account(Name = 'TestAccount', Industry = 'Tourism & Trade', Team_Lead__c = User.Id);
        insert testAcc;
        
        Contact testContact = new Contact(LastName = 'TestContact',AccountId =testAcc.Id);
        insert testContact;
        
        List<Asset> testAssets = new List<Asset>(); 
        Asset ass1=new Asset(Name = 'Asset1', Trial__c = testTrial.Id, AccountId = testAcc.Id, ContactId = testContact.Id);
        Asset ass2=new Asset(Name = 'Asset2', Trial__c = testTrial.Id, AccountId = testAcc.Id, ContactId = testContact.Id);
        testAssets.add(ass1);
        testAssets.add(ass2);
        string  gsRecordTypeID1 = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('Site Contact').getRecordTypeId();
        
        List<Contact> testContacts = new List<Contact>{
            new Contact(LastName = 'Contact1', Trial_Ref_Id__c = testAssets[0].Id, RecordTypeId = gsRecordTypeID1),
                new Contact(LastName = 'Contact2', Trial_Ref_Id__c = testAssets[1].Id, RecordTypeId = gsRecordTypeID1)
                };
                    
        // Call the method to test
        Test.startTest();
        JOBSheetDetails.saveRecord(testAssets, testContacts, testTrial,new List<Trial_Detail__c>{trialDetail},testAssets);
        JOBSheetDetails.getAssetOption();
        //trialDetails.saveDetails(testTrial, new List<Trial_Detail__c>{trialDetail});
        Test.stopTest();
        
        
    }
}