/*
Created By          : 
Created On          : 
@description        : 

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 06, 2023
@descrption         : This test class covered TrialFeedbackController.
*/
@isTest
public class TrialFeedbackControllerTest {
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
             Account testAccount = new Account(Name = 'Test Account',Industry= 'Tourism & Trade', BillingCity = 'South Melbourne', BillingStreet = '322-326 Coventry St', BillingState = 'Victoria', BillingPostalCode = '3205', BillingCountry = 'Australia', Team_Lead__c = uu.Id);
            insert testAccount;
            
            string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByDeveloperName().get('Authorized_Signatory').getRecordTypeId();
            Contact testContact = new Contact(LastName = 'Test Last Name', FirstName = 'Test First Name', Phone = '123-456-7890', Email = 'test@girikon.com', AccountId = testAccount.Id,recordtypeid=gsRecordTypeID,MailingCountry='Australia');
            insert testContact;
    
            Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', Team_Lead__c = uu.Id,
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id,CloseDate=System.today(), AccountId = testAccount.Id);
                                            
			insert opp;
 
            Trial__c testTrial = new Trial__c(Opportunity__c = opp.Id, Start_Date__c= date.Today(), Number_of_days__c = 20, Contact__c = testContact.Id
                                              , Status__c='Feedback Sent', Please_tell_us_about_the_overall_feedbac__c = 'Positive');
            insert testTrial;
            
            Trial__c testTrial1 = new Trial__c(Opportunity__c = opp.Id, Start_Date__c= date.Today(), Number_of_days__c = 20, Contact__c = testContact.Id,
                                              Please_tell_us_about_the_overall_feedbac__c = 'Negative' );
            insert testTrial1;
        }
        
    }
    @isTest
    public static void testGetPersonalDetail()
    {
        Trial__c trial = [Select Id,Please_tell_us_about_the_overall_feedbac__c,Status__c from Trial__c Where Please_tell_us_about_the_overall_feedbac__c = 'Positive'];
        Trial__c trial1 = [Select Id,Please_tell_us_about_the_overall_feedbac__c,Status__c from Trial__c Where Please_tell_us_about_the_overall_feedbac__c = 'Negative'];
        
        Test.startTest();
        TrialFeedbackController.getPersonalDetail(trial.Id);
        TrialFeedbackController.getTrialStatus(trial.Id);
        TrialFeedbackController.updateTrialRecord(trial);
        TrialFeedbackController.updateTrialRecord(trial1);
        //trialDetails.getTrialList(trial.Id);
        Test.StopTest();    
    }
}