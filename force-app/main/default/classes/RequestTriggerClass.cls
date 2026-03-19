/*
* Created By: Salman	
* Date : 2021
* Test Class : Completed .
* Test Class Name :RequestTriggerTest,TestHelper 
* Description: This Class is use for send acceptance proof copy to customer after customer approval.
* Last ModifiedDate : 26-12-2023
*/
public with sharing class RequestTriggerClass {

	@testVisible
	private static final String POST_APPROVE_ACTION_POPULATE_CONTRACT_WITH_SUBSIDY_DRAWDOWN = 'populate contract with subsidy drawdown data'.toLowerCase();
	
	// Before Insert.
    //Creates random tokens of 16 digits
    public static void generateTokens(List<Request__c> requests)
    {
        for(Request__c request:requests)
        {
            request.Generated_Token__c = Utils.GUID();
        }
    }

    //Before Update
    public static void updateOwner(List<Request__c> requests, Map<Id,Request__c> oldMap)
    {
        for(Request__c obj:requests)
        {
            if(obj.Assigned_To__c=='Account Manager' && obj.Assigned_To__c!=oldMap.get(obj.Id).Assigned_To__c)
            {
                obj.OwnerId=obj.CreatedById;
            }
        }
    }
    
    //After update 
    public static void afterUpdateAction(List<Request__c> requests, Map<Id,Request__c> oldMap)
    {
        Id recordTypeId =Schema.SObjectType.Request__c.getRecordTypeInfosByDeveloperName().get('Subsidy_Drawdown_Request').getRecordTypeId();
        Id recordTypeIdAcc =Schema.SObjectType.Request__c.getRecordTypeInfosByDeveloperName().get('Acceptance').getRecordTypeId();
        Set<Id> requestIdSet=new Set<Id>();
        Set<Id> reqIdSet=new Set<Id>();
        for(Request__c obj:requests)
        {
            if(obj.Status__c=='Contracts team approved' && obj.Status__c!=oldMap.get(obj.Id).Status__c && recordTypeId!=null && obj.RecordTypeId==recordTypeId && obj.Approval_Action__c!=oldMap.get(obj.Id).Approval_Action__c)
            {
                system.debug('tryed= '+obj.Status__c+' '+obj.Id+' '+obj.Approval_Action__c );
                 system.debug('tryed= '+oldMap.get(obj.Id).Status__c+' '+obj.Id+' '+oldMap.get(obj.Id).Approval_Action__c );
                requestIdSet.add(obj.Id);
            }
            else if(obj.Status__c=='Customer approved' && obj.Status__c!=oldMap.get(obj.Id).Status__c && recordTypeIdAcc!=null && obj.RecordTypeId==recordTypeIdAcc)
            {
                SendRequestPdfToCustomer.sendInvoiceToRemCustomer(obj.Id);
            }
            if(obj.Status__c=='Completed' && obj.Status__c!=oldMap.get(obj.Id).Status__c)
            {
                reqIdSet.add(obj.Id);
            }
        }
        createSubsidyDrawdown(requestIdSet);
        markAllRequestDetailCompleted(reqIdSet);
    }
    public static void createSubsidyDrawdown(Set<Id> requestIdSet )
    {
        Id subsidyDrawdownDetailRecordTypeId = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByDeveloperName().get('Subsidy_Drawdown_Detail').getRecordTypeId();
        List<Request_Detail__c> requestDetails = [select Id,
                                                  Request__r.Customer_Contract__c,
                                                  MSISDN_Lookup__c,
                                                  Equipment_Name__c,
                                                  Equipment_Serial_Number__c,
                                                  Equipment_Retail_Amount__c,
                                                  Addendum_Number__c,
                                                  Transaction_Date_Time__c,
                                                  Subsidy_Amount__c,
                                                  Cash_Amount__c,
                                                  Cash_Receipts_Voucher_Number__c,
                                                  Authorized_Signatory_Name__c,
                                                  Authorized_Signatory_Email_Address__c,
                                                  Request__c
                                                  from Request_Detail__c
                                                  where
                                                  RecordTypeId = :subsidyDrawdownDetailRecordTypeId and
                                                  Request__c in :requestIdSet
                                                 ];
        
        System.debug('processPopulateContractWithSubsidyDrawdown found requestDetails = '+requestDetails.size());
        
        List<Drawdown__c> drawdowns = new List<Drawdown__c>();
        for(Request_Detail__c requestDetail:requestDetails){
            Drawdown__c drawdown = new Drawdown__c();
            drawdown.MSISDN__c = requestDetail.MSISDN_Lookup__c;
            drawdown.Customer_Contract__c = requestDetail.Request__r.Customer_Contract__c;
            drawdown.Equipment_Name__c = requestDetail.Equipment_Name__c;
            drawdown.Equipment_Serial_Number__c = requestDetail.Equipment_Serial_Number__c;
            drawdown.Equipment_Retail_Amount__c = requestDetail.Equipment_Retail_Amount__c;
            drawdown.Addendum_Number__c = requestDetail.Addendum_Number__c;
            drawdown.Transaction_Date__c = Utils.convertDateTimeToDate(requestDetail.Transaction_Date_Time__c);
            drawdown.Subsidy_Amount__c = requestDetail.Subsidy_Amount__c;
            drawdown.Cash_Amount__c = requestDetail.Cash_Amount__c;
            drawdown.Cash_Receipts_Voucher_Number__c = requestDetail.Cash_Receipts_Voucher_Number__c;
            drawdown.Authorized_Signatory_Name__c = requestDetail.Authorized_Signatory_Name__c;
            drawdown.Authorized_Signatory_Email_Address__c = requestDetail.Authorized_Signatory_Email_Address__c;
            drawdown.Request__c=requestDetail.Request__c;
            drawdown.Request_Detail__c=requestDetail.Id;
            drawdowns.add(drawdown);
        }
        
        System.debug('processPopulateContractWithSubsidyDrawdown inserting drawdowns = '+drawdowns.size());
        if(!drawdowns.isEmpty()){
            insert drawdowns;
        }
    }
	
    public static void markAllRequestDetailCompleted(Set<Id> requestIdSet)
    {
        List<Request_Detail__c> reqDtlList=[SELECT Id, Connection_Completed__c, Request__c FROM Request_Detail__c WHERE Request__c IN:requestIdSet AND Connection_Completed__c=false];
        for(Request_Detail__c obj:reqDtlList)
        {
            obj.Connection_Completed__c=true;
        }
        if(!reqDtlList.isEmpty())
        {
            database.update(reqDtlList);
        }
    }
    
}