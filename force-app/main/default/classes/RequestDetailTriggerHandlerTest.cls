/*
* Created By: RK	
* Date : 26-12-2023
* Class Name : RequestDetailTriggerHandler,RequestDetailTrigger.
* Last ModifiedDate : 26-12-2023
*/
@isTest
public class RequestDetailTriggerHandlerTest {
   @testSetup
    static void makeData()
    {               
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
        system.debug('user data= '+user);
    }
    @isTest static void testInsertUpdateMSISDN() 
    {
		Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
        Id recordTypeId = Request__c.sObjectType.getDescribe().getRecordTypeInfosByDevelopername().get('Subsidy_Drawdown_Request').getRecordTypeId();
        Request__c request = TestHelper.createRequest(recordTypeId, contract, ban, account);
        insert request;
         Id subsidyDrawdownDetailRecordTypeId = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByDevelopername().get('Subsidy_Drawdown_Detail').getRecordTypeId();
        Request_Detail__c requestDetail = TestHelper.instanceRequestDetail(subsidyDrawdownDetailRecordTypeId, request);
        requestDetail.MSISDN__c='testMSISDNName';
        insert requestDetail;  
        Request_Detail__c requestDetail1 = TestHelper.instanceRequestDetail(subsidyDrawdownDetailRecordTypeId, request);
        requestDetail1.MSISDN__c='test1MSISDNName1';
        insert requestDetail1; 
        
        //this is code coverage for the updateMSISDN
        Id recordTypeIdICT = Request__c.sObjectType.getDescribe().getRecordTypeInfosByDevelopername().get('New_Connection').getRecordTypeId();
        Request__c requestICT = TestHelper.createRequest(recordTypeIdICT, contract, ban, account);
        insert requestICT;
         Id New_Connection_ICTRecordTypeId = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByDevelopername().get('New_Connection_Voice_Data').getRecordTypeId();
        Request_Detail__c requestDetailICT = TestHelper.instanceRequestDetail(New_Connection_ICTRecordTypeId, request);
        requestDetailICT.MSISDN__c='testMSISDNName';
        insert requestDetailICT;
        requestDetailICT.Connection_Completed__c=true;
        update requestDetailICT;
        
    }
    @isTest static void testCalculateTotalSubsisdyAmount() 
    {
		Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
        Id recordTypeId = Request__c.sObjectType.getDescribe().getRecordTypeInfosByDevelopername().get('Subsidy_Drawdown_Request').getRecordTypeId();
        Request__c request = TestHelper.createRequest(recordTypeId, contract, ban, account);
        insert request;
        Id subsidyDrawdownDetailRecordTypeId = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByDevelopername().get('Subsidy_Drawdown_Detail').getRecordTypeId();
        Request_Detail__c requestDetail = TestHelper.instanceRequestDetail(subsidyDrawdownDetailRecordTypeId, request);
        requestDetail.MSISDN__c='testMSISDNName';
        insert requestDetail;
        //Case 1
        requestDetail.Equipment_Retail_Amount__c=25;
        update requestDetail;
        //Case 2
        requestDetail.Equipment_Retail_Amount__c=10;
        update requestDetail;   
    }
}