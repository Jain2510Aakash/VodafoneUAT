public without sharing class SubsidyControler 
{
    @AuraEnabled
    public static List<OpportunityLineItem> getOppLineItem(String recordId)
    {
        List<OpportunityLineItem> lineItem=[SELECT Id,Quantity ,Product2.Name, Unit_Price__c, GST__c, Product2Id, ProductCode, OpportunityId FROM OpportunityLineItem WHERE OpportunityId=:recordId AND Product2.Subsidy_Applicable__c=true];
        return lineItem;
    }

    @AuraEnabled
    public static wrapperDetail getDetails(String recordId)
    {
        wrapperDetail rtnObj=new wrapperDetail();
        List<Opportunity> oppList=[SELECT Id,AccountId, Name, OwnerId, Team_Lead__c, Line_Manager__c FROM Opportunity WHERE Id=:recordId];
        List<User> getUser = [SELECT Id, Username, Name, UserRoleId, UserRole.Name FROM User WHERE Id =: UserInfo.getUserId() LIMIT 1];
        List<Subsidy_Descritpion__mdt> mcs = Subsidy_Descritpion__mdt.getAll().values();
        rtnObj.userDtl=getUser[0];
        rtnObj.opportunityDtl=oppList[0];
        rtnObj.mcs=mcs;
        return rtnObj;
    }
    @AuraEnabled
    public static List<Subsidy__c> getSubsidyList(String recordId)
    {
        List<Subsidy__c> subList=[SELECT Id,Opportunity__r.Currency_Type__c, Total_Amount__c, Account__r.Name, Opportunity__r.Name, Name,CreatedDate FROM Subsidy__c WHERE Opportunity__c=:recordId];
        return subList;
    }
    @AuraEnabled
    public static void saveDetail(Subsidy__c obj)
    {
        DataBase.insert(obj);
    }
    public class wrapperDetail
    {
        @AuraEnabled public User userDtl;
        @AuraEnabled public Opportunity opportunityDtl; 
        @AuraEnabled public List<Subsidy_Descritpion__mdt> mcs;
          
    }
}