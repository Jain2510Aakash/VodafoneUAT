public without sharing class SiteLocationDetails 
{
    @AuraEnabled
    public static void  saveSiteDetails(Account obj)
    {
        Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Site').getRecordTypeId();          
        obj.RecordTypeId=recordTypeId;    
      DataBase.Insert(obj);
    }
    @AuraEnabled
    public static String  getAccountId(String recordId)
    {
        List<Opportunity> oppList=[SELECT Id, AccountId  FROM Opportunity WHERE Id=:recordId];
        return oppList[0].AccountId;
    }
    @AuraEnabled
    public static List<Account> getSiteAccountList(String recordId)
    {
        System.debug('recordId= '+recordId);
        List<Account> accList=[SELECT Id,Name,ParentId,Parent.Name,BillingCountry,BillingCity,BillingState,BillingStreet,BillingPostalCode FROM Account WHERE ParentId=:recordId];
        System.debug('Accountlist= '+accList.Size());
        return  accList;
    }
}