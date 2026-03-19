//Create contact trigger
/*
* Created By: RK	
* Date : 26-12-2023
* Test Class Name : EquipmentDetailTest
* Last ModifiedDate : 26-12-2023
*/
public without sharing class EquipmentDetail {
    @AuraEnabled
    public static wrapperDetail getDetails(string recordId)
    {
        wrapperDetail rtnObj=new wrapperDetail();
        List<Opportunity> personalDtl=[SELECT Id,AccountId,Owner.Email,Owner.FirstName,Owner.LastName,Owner.Phone,Account.Name,
        ICT_Sales_Executive__r.Email,ICT_Sales_Executive__r.FirstName,ICT_Sales_Executive__r.LastName,ICT_Sales_Executive__r.Phone FROM Opportunity WHERE Id=:recordId];     

        List<Asset> assetLists=[Select Id,Name,AccountId,Quantity,SerialNumber,Status,Customer_Account__c,Opportunity__c FROM Asset WHERE Opportunity__c=:recordId];
        List<Site_Location_Details__c> locationList=[SELECT Id,Name,Account__c,Contact__c,Opportunity__c,Status__c,Completion_Date__c,Account__r.Name,Account__r.BillingStreet, Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.BillingCountry,Contact__r.LastName, Contact__r.FirstName, Contact__r.Phone, Contact__r.Email FROM Site_Location_Details__c WHERE Opportunity__c=:recordId];
        rtnObj.oppObj=personalDtl[0];
        rtnObj.todayDate=system.Today();
        rtnObj.assetList=assetLists;
        rtnObj.locationList=locationList;
        return rtnObj;
    }

    @AuraEnabled
    public static List<Asset> getAssetList(String recordId)
    {
        List<Asset> assetLists=[Select Id,Name,AccountId,Account.Name,Trial__c,Quantity,SerialNumber,Status,Customer_Account__c,Customer_Account__r.Name,Opportunity__c,Opportunity__r.Name FROM Asset WHERE Opportunity__c=:recordId];
        return assetLists;
    }
    @AuraEnabled
    public static List<Account> getSiteLocation(String recordId)
    {
        List<Account> accountList=new List<Account>();
        List<Opportunity> accObj=[SELECT Id,AccountId FROM Opportunity where id=:recordId];
        if(!accObj.isEmpty())
        {
            accountList=[Select Id,Name FROM Account WHERE parentId=:accObj[0].AccountId AND RecordType.DeveloperName='Site'];
        }        
        return accountList;
    }
    @AuraEnabled
    public static void saveRecord(List<Asset> assestList,List<Asset> deleteableList,List<Contact> conList, List<Site_Location_Details__c> siteList)
    {
        system.System.debug('conlist= '+conList);
        Map<String, String> accContactMap = new Map<String, String>();
        if(!conList.isEmpty())
        {
            Id contactRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Site_Contact').getRecordTypeId(); 
            for(Contact obj:conList)
            {
                obj.RecordTypeId=contactRecordTypeId;
            }
            DataBase.insert(conList);
            for(Contact obj:conList)
            {
                accContactMap.put(obj.AccountId,obj.Id);
            }
        }
        if(!siteList.isEmpty())
        {
            system.System.debug('conlist1= '+conList);
            if(!conList.isEmpty())
            {
                for(Site_Location_Details__c obj:siteList)
                {
                    if(string.isBlank(obj.Contact__c) && accContactMap.containsKey(obj.Account__c))
                    {
                        obj.Contact__c=accContactMap.get(obj.Account__c);
                    }
                }
            }
            database.upsert(siteList);
        }
        database.upsert(assestList);  
        if(!deleteableList.isEmpty())
        {
            database.delete(deleteableList);
        }
    }
    public class wrapperDetail
    {
        @AuraEnabled public Opportunity oppObj;
        @AuraEnabled public Date todayDate;       
        @AuraEnabled public List<Asset> assetList;   
        @AuraEnabled public List<Site_Location_Details__c> locationList;  
    }
}