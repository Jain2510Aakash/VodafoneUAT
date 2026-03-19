/*
Created By          : 
Created On          : 
@description        : 

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 06, 2023
@descrption         : This test class covered CustomFileUploadLWCCtr.
*/
@isTest
public class CustomFileUploadLWCCtrlTest {
    
    @testSetup
    static void setupTestData(){
        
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
        Account a=new Account(Name='test account',Industry = 'Tourism & Trade' ,Team_Lead__c=user.Id);
		insert a;
            
        Contact con = new Contact(FirstName='Test', LastName='Contact', Email='chetan.singh@girikon.com');
        insert con;
        
        Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', Team_Lead__c = user.Id,
            ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id, CloseDate=System.today(), contact__c=con.id,SignOff_File_Uploaded__c = false);
        insert opp;
            
        Opportunity opp1 = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', Team_Lead__c = user.Id,
            ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id, CloseDate=System.today(),SignOff_File_Uploaded__c = true, AccountId = a.Id);
        insert opp1;    
        }
    }
    
     @isTest
    public static void testCheckFileUploaded() 
    {
        String Ids = [Select Id From Opportunity where  SignOff_File_Uploaded__c = false].Id;     
        Test.startTest();
        CustomFileUploadLWCCtrl.checkFileUploaded(Ids);
        Test.stopTest();
    }
    
     @isTest
    public static void testUploadFile() 
    {
        String Ids = [Select Id From Opportunity where  SignOff_File_Uploaded__c = false].Id;
        String data = '[{"fileName":"Proof of Income","fileData":{"filename":"Proof of Income.txt","base64":"SGVsbG8gVGVzc3Q=",';
           data += '"recordId":\"'+Ids+'\"}}]';
        
        Test.startTest();
        CustomFileUploadLWCCtrl.uploadFile(Ids, data);
        CustomFileUploadLWCCtrl.uploadFile1('SGVsbG8gVGVzc3Q', 'Proof of Income.txt', Ids);
        Test.stopTest();
    }
    
    @isTest
    public static void testUploadFileNegative() 
    {
        String Ids = [Select Id From Opportunity where  SignOff_File_Uploaded__c = true].Id;
        String data = '[{"fileName":"Proof of Income","fileData":{"filename":"Proof of Income.txt","base64":"SGVsbG8gVGVzc3Q=",';
           data += '"recordId":\"'+Ids+'\"}}]';
        Test.startTest();
        CustomFileUploadLWCCtrl.uploadFile(Ids, data);
        Test.stopTest();
    }
    
}