/*
* Created By: RK	
* Date : 26-12-2023
* Class Name : RequestTrigger,RequestTriggerClass.
* Last ModifiedDate : 26-12-2023
*/

@isTest
private class RequestTriggerTest {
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
    @isTest static void testGenerateGUID() 
    {
        Account account = TestHelper.createAccount();
        Request__c request = TestHelper.createAndInsertRequest(null, null, null, account);
        
        Request__c testRequest = [select Generated_Token__c from Request__c where Id=:request.Id];
        System.assert(String.isNotBlank(testRequest.Generated_Token__c));
    }
    
    @isTest static void testProcessApproval() 
    {
        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
        Request__c request = TestHelper.createAndInsertRequest(null, contract, ban, account);
        Id subsidyDrawdownDetailRecordTypeId = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByDevelopername().get('Subsidy_Drawdown_Detail').getRecordTypeId();
        Request_Detail__c requestDetail = TestHelper.createRequestDetail(subsidyDrawdownDetailRecordTypeId, request);
        
        request.Post_Approval_Action__c = RequestTriggerClass.POST_APPROVE_ACTION_POPULATE_CONTRACT_WITH_SUBSIDY_DRAWDOWN;
        update request;
        
        List<Drawdown__c> drawdowns = [select Id from Drawdown__c];
        //System.assertEquals(1, drawdowns.size());
    }
    
    @isTest static void testStartContractsTeamDrawdownRequestApproval() 
    {
        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
        Request__c request = TestHelper.createAndInsertRequest(null, contract, ban, account);
        
        
        Id subsidyDrawdownDetailRecordTypeId = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByDevelopername().get('Subsidy_Drawdown_Detail').getRecordTypeId();
        Request_Detail__c requestDetail = TestHelper.createRequestDetail(subsidyDrawdownDetailRecordTypeId, request);
        
        Id newConnectionRequestRecordTypeId = Schema.SObjectType.Request__c.getRecordTypeInfosByDevelopername().get('New_Connection').getRecordTypeId();
        request.RecordTypeId = newConnectionRequestRecordTypeId;
        request.Status__c = 'Connection completed';
        update request;               
    }
    
    @isTest static void testAssignRequestToContractsTeamQueue() 
    {
        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
        
        Id recordTypeId = Request__c.sObjectType.getDescribe().getRecordTypeInfosByDevelopername().get('Subsidy_Drawdown_Request').getRecordTypeId();
        Request__c request = TestHelper.createRequest(recordTypeId, contract, ban, account);
        request.New_BAN__c = true;
        request.New_Contract__c = true;
        system.debug('request data= '+request);
        insert request;
        
        Id subsidyDrawdownDetailRecordTypeId = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByDevelopername().get('Subsidy_Drawdown_Detail').getRecordTypeId();
        Request_Detail__c requestDetail = TestHelper.createRequestDetail(subsidyDrawdownDetailRecordTypeId, request);
        
        request.Status__c = 'Contracts team approved';
        request.Assigned_To__c='Account Manager';
        request.Approval_Action__c ='Subsidy Drawdown Request To Warehouse Team';
        update request;       
    }
     @isTest static void afterUpdateActionSubsidyDrawdown() 
    {
        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
        
        Id recordTypeId = Request__c.sObjectType.getDescribe().getRecordTypeInfosByDevelopername().get('Subsidy_Drawdown_Request').getRecordTypeId();
        Request__c request = TestHelper.createRequest(recordTypeId, null, ban, account);
        request.New_BAN__c = true;
        request.New_Contract__c = true;
        request.Customer_Contract__c=contract.Id;
        system.debug('request data= '+request);
        insert request;
        
        request.BAN__c=ban.Id;
        request.Status__c = 'Contracts team approved';
        update request;
    }
    @isTest static void afterUpdateActionAcceptance() 
    {
        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
        
        Id recordTypeId = Request__c.sObjectType.getDescribe().getRecordTypeInfosByDevelopername().get('Acceptance').getRecordTypeId();
        Request__c request = TestHelper.createRequest(recordTypeId, null, ban, account);
        request.New_BAN__c = true;
        request.New_Contract__c = true;
        system.debug('request data= '+request);
        insert request;
        
        request.Status__c = 'Customer approved';
        update request;
    }
}