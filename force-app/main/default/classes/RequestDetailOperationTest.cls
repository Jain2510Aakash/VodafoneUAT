/*
* Created By: RK	
* Date : 26-12-2023
* Class Name : RequestDetailTriggerHandler,RequestDetailTrigger.
* Last ModifiedDate : 27-12-2023
*/
@isTest
public class RequestDetailOperationTest {
    
    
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
    @isTest static void testInsertUpdateMSISDN2() 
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
        RequestDetailOperation.getRequestDetailList(requestDetailICT.id);
        RequestDetailOperation.getBasicDetail(requestICT.id);
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Id,Connection_Completed__c,Concealed_ID__c,Connection_Type__c,Credit_Limit_Data__c,Credit_Limit_Voice__c,End_Date__c,IDD__c,MSISDN__c,Notes__c,Postpay_Recharge__c,Postpay_Simcard__c,Prepay_Simcard__c,Product_Name__c,Receipt_No__c,Roaming_Data_g__c,Roaming_Voice__c,Start_Date__c,Static_IP__c,User_Name__c,Prepay_to_PostPay_Porting__c,Business_talks_CUG__c,Broadband_Plan__c,Smart_Plans__c,Voice_Plan__c,VAS_Plan__c,Telemetry_Plan__c \n a05BI0000028bdxYAA,false,false,New Connection,23,50,,false,,,false,Test 1,Simcard 1,,REC-101,false,false,,false,,,false,,,,,'),
            IsMajorVersion = true
        );
        insert contentVersion;    
        List<ContentDocument> documents = [
            SELECT Id, Title, LatestPublishedVersionId 
            FROM ContentDocument
        ];
        
        //create ContentDocumentLink  record 
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = requestICT.id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.ShareType = 'V';
        insert cdl;
        
        //ContentVersion testContent = [SELECT ContentDocumentId FROM ContentVersion where Id = :testContentInsert.Id]; 
        RequestDetailOperation.uploadFileContent(contentVersion.contentdocumentid ,'New_Connection');
    }
    @isTest static void testInsertUpdateMSISDNRK() 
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
        RequestDetailOperation.getRequestDetailList(requestDetailICT.id);
        RequestDetailOperation.getBasicDetail(requestICT.id);
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Id,BT__c,Connection_Completed__c,Concealed_ID__c,Connection_Type__c,Credit_Limit_Data__c,Credit_Limit_Voice__c,End_Date__c,IDD__c,MSISDN__c,Notes__c,Postpay_Recharge__c,Postpay_Simcard__c,Prepay_Simcard__c,Product_Name__c,Receipt_No__c,Roaming_Data_g__c,Roaming_Voice__c,Start_Date__c,Static_IP__c,User_Name__c,Voice_Plan__c,Prepay_to_PostPay_Porting__c,Business_talks_CUG__c,Broadband_Plan__c,Smart_Plans__c,VAS_Plan__c,Telemetry_Plan__c \n a05BI0000028bdxYAA,,false,false,New Connection,23,50,,false,,,false,Test 1,Simcard 1,,REC-101,false,false,,false,,,false,,,,,'),
            IsMajorVersion = true
        );
        insert contentVersion;    
        List<ContentDocument> documents = [
            SELECT Id, Title, LatestPublishedVersionId 
            FROM ContentDocument
        ];
        
        //create ContentDocumentLink  record 
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = requestICT.id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.ShareType = 'V';
        insert cdl;
        
        //ContentVersion testContent = [SELECT ContentDocumentId FROM ContentVersion where Id = :testContentInsert.Id]; 
        RequestDetailOperation.deleteFile(contentVersion.contentdocumentid ,requestICT.id);
    }
    @isTest static void testInsertUpdateMSISDN1() 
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
        RequestDetailOperation.getRequestDetailList(requestDetailICT.id);
        RequestDetailOperation.getBasicDetail(requestICT.id);
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Id,Equipment_Name__c,Equipment_Serial_Number__c,Equipment_Retail_Amount__c,Data_Plan__c \n a05Az000002mUibIAE,test,test,12,Flix_Ultra'),
            IsMajorVersion = true
        );
        insert contentVersion;    
        List<ContentDocument> documents = [
            SELECT Id, Title, LatestPublishedVersionId 
            FROM ContentDocument
        ];
        
        //create ContentDocumentLink  record 
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = requestICT.id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.ShareType = 'V';
        insert cdl;
        
        //ContentVersion testContent = [SELECT ContentDocumentId FROM ContentVersion where Id = :testContentInsert.Id]; 
        RequestDetailOperation.uploadFileContent(contentVersion.contentdocumentid ,'Acceptance');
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
        RequestDetailOperation.getRequestDetailList(requestDetailICT.id);
        RequestDetailOperation.getBasicDetail(requestICT.id);
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Id,Bandwidth__c,Description_of_Service__c,Revenue_VEP__c,Revenue_VIP__c,Service_Type__c,Site_Name__c,Subscription_Name__c,Number_of_Users__c,Domain_Hosting__c,Channels__c,WAN_Internet_Link_Mbps__c,Number_of_AP_Indoor__C,Number_of_AP_Outdoor__c,Number_of_POE_Switch__c,Rackspace_Unit__c,Tupe_of_Equipments_Device__c,Total_Power_Consumption_watts__c,CPU__c,RAM_GB__c,Storage_GB__c,Internet_On_Server_Mbps__c,Branch__c,Connectivity_Type__c,Attendant_Console__c,Billing_Number__c,Call_Grabber__c,Call_Rates__c,Cloud_Voice__c,DID__c,Hunting_Hunt_Group__c,IVR__c,Meet_me_Conferencing__c,PC_Client__c,Phone_App__c,Phones__c,Plan_Name__c,Support__c,Trunk__c,Video_Collaboration__c \n a05BI0000028k4XYAQ,test1234,test,23,25.07,Dedicated Internet,testsitename,,,false,,,,,,,,,,,,,,,false,,false,,false,,false,false,false,false,false,false,,,,false'),
            IsMajorVersion = true
        );
        insert contentVersion;    
        List<ContentDocument> documents = [
            SELECT Id, Title, LatestPublishedVersionId 
            FROM ContentDocument
        ];
        
        //create ContentDocumentLink  record 
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = requestICT.id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.ShareType = 'V';
        insert cdl;
        
        //ContentVersion testContent = [SELECT ContentDocumentId FROM ContentVersion where Id = :testContentInsert.Id]; 
        RequestDetailOperation.uploadFileContent(contentVersion.contentdocumentid ,'New_Connection_ICT');
    }
}