/* 
Created By          : 
Created On          : 
@description        : 
Test Class          : This test class covered trialDetailsTest.

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 08, 2023
@description        : I have written the all test method.
*/
@isTest
private class trialDetailsTest {

 @testSetup
    static void setupTestData(){
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        string  opportunityRecordTypeID = Schema.getGlobalDescribe().get('Opportunity').getDescribe().getRecordTypeInfosByName().get('ICT').getRecordTypeId();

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
            Account testAccount = new Account(Name = 'Test Account', Industry='Tourism & Trade', Team_Lead__c= uu.Id, BillingStreet = 'B-24',
                                              BillingCity = 'Noida', BillingState = 'Uttar Pradesh', BillingPostalCode = '201301', BillingCountry = 'India');
        	insert testAccount;
        
            // Create a test contact
            
            Contact testContact = new Contact(
                FirstName = 'Test',
                LastName = 'Contact',
                Email='chetan.singh@girikon.com',
                Phone = '123-456-7890',
                RecordTypeId = gsRecordTypeID,
                AccountId = testAccount.Id
            );
            insert testContact; 
            
            string  AsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByDeveloperName().get('Authorized_Signatory').getRecordTypeId();
            Contact testContact1 = new Contact(
                FirstName = 'Test',
                LastName = 'Contact1',
                Email='chetan.singh@girikon.com',
                Phone = '123-456-7890',
                RecordTypeId = AsRecordTypeID,
                AccountId = testAccount.Id
            );
            insert testContact1;
            
            Opportunity testOpp = new Opportunity(
                Name = 'Test',
                closeDate= date.Today(),
                Contact__c = testContact.Id,
                RecordTypeId = opportunityRecordTypeID,
                AccountId = testAccount.Id,
                StageName= 'Requirements Gathering',
               	ICT_Sales_Executive__c = user1.Id,
                Team_Lead__c = uu.Id,
                Line_Manager__c = user2.Id,
                Industry__c = 'Tourism & Trade'
            );
            insert testOpp;
            // Create a test Trial record
            Trial__c testTrial = new Trial__c(Service_Description__c = 'Test Service Description', Start_Date__c= date.Today().addDays(-3), First_Authorized_Signatory__c = Null, Contact__c= testContact.Id, Opportunity__c= testOpp.Id,Number_of_days__c =10 );
            insert testTrial;
            
            Trial_Detail__c trialDetail = new Trial_Detail__c();
            trialDetail.Name ='test trail';
            trialDetail.Trial__c = testTrial.Id;
            insert trialDetail;
        }
        
    }
    
     @isTest
    static void testTrailDetailsMethods() 
    {
        Trial__c trialObj = [Select Id,Name,Service_Description__c,Opportunity__r.Contact__c,Opportunity__r.Line_Manager__r.Email,Opportunity__r.Team_Lead__r.Email,Opportunity__r.Owner.Email,Opportunity__r.ICT_Sales_Executive__r.Email,Contact__c,Service_Type__c From Trial__c];
        Trial_Detail__c td = [Select Id, Name From Trial_Detail__c];
        Opportunity opp=[Select Id,Name From Opportunity];
        Contact c=[Select Id From Contact Where LastName = 'Contact'];
        Account acc=[Select Id From Account];
        
		Trial__c testTrial = new Trial__c(Trial__c=trialObj.Id,Service_Description__c = 'Test Service Description', Start_Date__c= date.Today(), Contact__c=c.Id,Opportunity__c= opp.Id,Number_of_days__c =10 );
        
        Trial_Detail__c trialDetail = new Trial_Detail__c();
        trialDetail.Name ='test trail';
        trialDetail.Trial__c = trialObj.Id;
        
        
        /*trialDetails.InputVariables ti=new trialDetails.InputVariables();
        ti.currentTrialId.add(trialObj.Id);
        System.debug('request==>'+ti);*/
        Test.StartTest();
        trialDetails.getTrialList(trialObj.Id);
        trialDetails.sendForFeedback(trialObj.Id);
        trialDetails.saveDetails(testTrial, new List<Trial_Detail__c>{trialDetail});
        trialDetails.getRecordType(opp.Id);
        trialDetails.getTrialsDtlList(td.Id);
        trialDetails.saveTrialsDetails(new List<Trial_Detail__c>{trialDetail});
        trialDetails.deleteRecord(td);
        trialDetails.getSiteOption(acc.Id);
        //trialDetails.sendTrialStartToCustomer(new List<trialDetails.InputVariables>{ti});
        trialDetails.sendStartTrialEmail(trialObj);
        Test.StopTest();
    }
    
}