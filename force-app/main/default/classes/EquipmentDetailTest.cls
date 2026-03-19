//Create contact trigger
/*
* Created By: RK	
* Date : 26-12-2023
* Class Name : EquipmentDetail
* Last ModifiedDate : 26-12-2023
*/
@isTest
public class EquipmentDetailTest {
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
            String accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
            Account accCustomer=new Account(Name='test account',Industry = 'Tourism & Trade',team_Lead__c = user.id,RecordTypeId=accountRecordTypeId,
                                  Website = 'www.testvoda.com',Employer_Address__c = '125 Test St',Number_of_Employees__c = 'Individual',
                                  Type = 'Competitor',BillingPostalCode ='202001');
            insert accCustomer;
            String accountRecordTypeIdSite = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Site').getRecordTypeId();
            Account accSite=new Account(Name='test account',ParentId = accCustomer.Id,RecordTypeId=accountRecordTypeIdSite);
            insert accSite;
            
            //String ConrecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
            //Contact con = new Contact(FirstName='Test', LastName='Contact', Email='chetan.singh@girikon.com', RecordTypeId= ConrecordTypeId);
            //insert con;
            Id oppRecordType = Schema.SObjectType.Opportunity.getRecordTypeInfosByDevelopername().get('Mobile').getRecordTypeId();
            Opportunity opp = new Opportunity(Name='Test Opportunity',RecordTypeId=oppRecordType, StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', Team_Lead__c = user.Id,
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id, CloseDate=System.today(), AccountId = accCustomer.Id
                                              ,Opportunity_Score__c='Low',Requirement_Gathering_Status__c = 'Received');
            insert opp;
            
            
            
        }
    }
    
    
    @isTest static void saveRecordTest(){
        List<Account> accList = [Select Id From Account where recordType.name='Site'];
        List<Opportunity> oppList = [Select id From Opportunity];
        List<Contact> conList = new List<Contact>();
        Contact con1 = new Contact(FirstName='Test', LastName='Contact', Email='test1.singh@girikon.com', AccountId=accList[0].id);
        conList.add(con1);
        //Contact con2 = new Contact(FirstName='Test', LastName='Contact', Email='test2.singh@girikon.com', RecordTypeId= ConrecordTypeId);
        List<Site_Location_Details__c> siteList = new List<Site_Location_Details__c>();
        Site_Location_Details__c siteObj = new Site_Location_Details__c(name='SiteTest1',Account__c=accList[0].id);
        siteList.add(siteObj);
        List<Asset> assetList = new List<Asset>();
        assetList.add(new Asset(name='Asset1',AccountId=accList[0].id));
        
        List<Asset> assetDelList = new List<Asset>();
        Asset assetObj = new Asset(name='Asset2');
        assetObj.AccountId=accList[0].id;
        insert assetObj;
        assetDelList.add(assetObj);
        
        Test.startTest();
        EquipmentDetail.saveRecord(assetList,assetDelList,conList,siteList);
        EquipmentDetail.getDetails(oppList[0].id);
        EquipmentDetail.getAssetList(oppList[0].id);
        EquipmentDetail.getSiteLocation(oppList[0].id);
        Test.stopTest();
        
	}
}