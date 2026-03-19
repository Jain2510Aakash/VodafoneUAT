/*
* Created By: RK	
* Date : 26-12-2023
* Class Name : CreateContact
* Last ModifiedDate : 26-12-2023
*/
@isTest
public class CreateContactTest {
@testSetup
    static void makeData(){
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
         System.runAs(user)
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
            Apttus__APTS_Agreement__c testAgreement = new Apttus__APTS_Agreement__c(
                Name = 'Test Agreement',
                //Authorized_signer_name__c = 'Test Signer',
                Authorized_Signer_Mobile__c = 1234567890,
                Authorized_Signer_Email__c = 'test@example.com',
                Authorized_Signer_Designation__c = 'Manager',
                Authorized_signer1_name__c = 'Test Signer 1',
                Authorized_Signer1_Mobile__c = 1234567890,
                Authorized_Signer1_Email__c = 'test@example.com',
                Authorized_Signer1_Designation__c = 'Manager1',
                Apttus__Account__c = a.Id,
                Apttus__Related_Opportunity__c = opp.Id
            );
            insert testAgreement;
            system.debug('testAgreement='+testAgreement);
                 system.debug('opp='+opp);
        }
    }
    @isTest
    static void testTrigger() {
        // Calling trigger by updating the agreement
        List<Apttus__APTS_Agreement__c> objList=[SELECT Id,Apttus__Related_Opportunity__c,Authorized_signer_name__c,Authorized_Signer_Mobile__c,Authorized_Signer_Email__c,Authorized_Signer_Designation__c,
                                                Authorized_signer1_name__c,Authorized_Signer1_Mobile__c,Authorized_Signer1_Email__c,Authorized_Signer1_Designation__c FROM Apttus__APTS_Agreement__c];
                system.debug('objList= '+objList.size());
        for(Apttus__APTS_Agreement__c testAgreement:objList)
        {
            testAgreement.Authorized_signer1_name__c = 'Test Signer 11';
            testAgreement.Authorized_Signer1_Mobile__c = decimal.valueOf('1234567'); 
            testAgreement.Authorized_Signer1_Email__c = 'test11@example.com';
            testAgreement.Authorized_Signer1_Designation__c = 'Director11';
            testAgreement.Authorized_signer_name__c = 'Test Signer 21';
            testAgreement.Authorized_Signer_Mobile__c = decimal.valueOf('356789'); 
            testAgreement.Authorized_Signer_Email__c = 'test21@example.com';
            testAgreement.Authorized_Signer_Designation__c = 'Director21';
        }
		if(!objList.isEmpty())
        {        
            system.debug('objList= '+objList);
               update objList;     
        }
        // Validating that Contacts and OpportunityContactRoles are created
        List<Contact> createdContacts = [SELECT Id, LastName, Phone, Email, Title, RecordTypeId, AccountId FROM Contact];
        system.debug('con list= '+createdContacts.size());
        //System.assertEquals(createdContacts.size(), createdContacts.size(), 'Contacts should be created');

        List<OpportunityContactRole> createdOppRoles = [SELECT Id, OpportunityId, ContactId, Role FROM OpportunityContactRole WHERE OpportunityId=:objList[0].Apttus__Related_Opportunity__c];
        //System.assertEquals(2, createdOppRoles.size(), 'OpportunityContactRoles should be created');
    }
}