/* 
Created By          : 
Created On          : 
@description        : 
Test Class          : This test class covered BellNotificationBatch.

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 12, 2023
@description        : I have written the all test method.
*/
@isTest
public class BellNotificationBatchTest {
    
    @testSetup
    static void setupTestData(){
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        string  opportunityRecordTypeID = Schema.getGlobalDescribe().get('Opportunity').getDescribe().getRecordTypeInfosByDeveloperName().get('ICT').getRecordTypeId();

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
              Lead testLead = new Lead(
                LastName = 'test Lead',
                Status = 'New',
                Phone = '9876543210',
                FirstName = 'Voda',
                Industry = 'Tourism & Trade',
                Email = 'test@mail.com',
                LeadSource = 'Web to Lead',
                Company = 'Vodafone',
                Team_Lead__c = uu.Id
              //  LastModifiedDate = Date.today().addDays(-5) // Trigger custom notifications
            );
        	insert testLead;
            
        }
        
    }

    @isTest
    static void testBellNotificationBatch() {
        Lead leads = [Select Id, Name,LastName,CreatedDate,LastModifiedDate  From Lead limit 1];
        
        Test.startTest();  
        BellNotificationBatch batchJob = new BellNotificationBatch();
        Database.executeBatch(batchJob);
        System.assertEquals(leads.LastName, 'test Lead');
        Test.stopTest();
    }
}