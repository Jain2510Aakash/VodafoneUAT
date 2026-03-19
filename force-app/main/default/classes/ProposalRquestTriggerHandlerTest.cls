/*
Created By          : Girikon (Chetan Singh)
Created On          : Dec 07, 2023
@description        : This test class covered ProposalRquestTriggerHandler.

Modification log --
Modified By         : 
Modified On         : 
@descrption         : 
*/
@isTest
public class ProposalRquestTriggerHandlerTest {
    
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
        System.runAs(user1)
        {   
            String accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
            Account a1=new Account(Name='Parent Account',Industry = 'Tourism & Trade' ,Team_Lead__c=user.Id, RecordTypeId = accountRecordTypeId);
            insert a1;
            
            Account a=new Account(Name='test account',Industry = 'Tourism & Trade' ,Team_Lead__c=user.Id, ParentId = a1.Id,
                                  Website = 'www.testvoda.com',Employer_Address__c = '125 Test St',Number_of_Employees__c = 'Individual',
                                  Type = 'Competitor',BillingPostalCode ='202001');
            insert a;
            
            String ConrecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
            Contact con = new Contact(FirstName='Test', LastName='Contact', Email='chetan.singh@girikon.com', RecordTypeId= ConrecordTypeId);
            insert con;
            
            Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', Team_Lead__c = user.Id,
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id, CloseDate=System.today(), AccountId = a.Id
                                              ,Opportunity_Score__c='Low',Requirement_Gathering_Status__c = 'Received', Contact__c = con.Id);
            insert opp;
            
            
            Date currentDate = Date.newInstance(2023, 1, 1); // Choose a date as per your test scenario
        		Test.setCurrentPageReference(new PageReference('testPage'));
            Praposal_Request__c testPraposalRequest = new Praposal_Request__c(
                Name = 'Test Proposal Request',
                Opportunity__c = opp.Id,
                Line_Manager__c = user2.Id,
                Status__c = 'Sent For Approval',
                Sent_Date__c = currentDate // Set the date to be 3 days ago for testing
            );
            insert testPraposalRequest;
            
            
        }
    }
    
    @isTest
    static void testSentProposalToCustomer() {
        // Create test data
       // Praposal_Request__c proposal = new Praposal_Request__c(Status__c = 'Accept By Line Manager'); // Adjust status as needed
        //insert proposal;
        Praposal_Request__c proposal =[Select Id, Name, Opportunity__c, opportunity__r.Contact__c,
                                               line_Manager__c,Status__c, Sent_Date__c From Praposal_Request__c];
        
        ProposalRquestTriggerHandler.InputVariables inputVariables = new ProposalRquestTriggerHandler.InputVariables();
            
        inputVariables.currentProposalId=new List<String>{proposal.id};
        
        // Trigger the sentProposalToCustomer method
        Test.startTest();
        ProposalRquestTriggerHandler.sentProposalToCustomer(new List<ProposalRquestTriggerHandler.InputVariables>{inputVariables});
        Test.stopTest();
        
        // Add assertions as needed
        // Example: System.assertEquals('Expected Value', proposal.Status__c);
    }
    
    
}