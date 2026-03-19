public without sharing class JOBSheetDetails 
{
    @AuraEnabled
    public static wrapperDetail getPersonalDetails(string recordId)
    {
        wrapperDetail rtnObj=new wrapperDetail();
        List<Trial__c> personalDtl=[SELECT Id,Status__c,Opportunity__c,Opportunity__r.AccountId,Service_Description__c,Comments__c,Other_Notes__c,Opportunity__r.Owner.Email,Opportunity__r.Owner.FirstName,Opportunity__r.Owner.LastName,Opportunity__r.Owner.Phone,Opportunity__r.Account.Name,
        Opportunity__r.ICT_Sales_Executive__r.Email,Opportunity__r.ICT_Sales_Executive__r.FirstName,Opportunity__r.ICT_Sales_Executive__r.LastName,Opportunity__r.ICT_Sales_Executive__r.Phone FROM Trial__c WHERE Id=:recordId];

        List<Trial_Detail__c> trialDtlList=[Select Id,Status__c,Account__c,Account__r.Name,Account__r.BillingStreet, Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.BillingCountry,
                                            Contact__c,Contact__r.LastName, Contact__r.FirstName, Contact__r.Phone, Contact__r.Email,Completion_Date__c FROM Trial_Detail__c WHERE Trial__c =:recordId AND Account__c!=null];

        List<Asset> assetLists=[Select Id,Name,AccountId,Trial__c,Quantity,SerialNumber,Status,Customer_Account__c,Opportunity__c FROM Asset WHERE Trial__c=:recordId];


        Id contactRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Site_Contact').getRecordTypeId();  
        rtnObj.recordTypeId=contactRecordTypeId;                                            
        rtnObj.trialObj=personalDtl[0];
        rtnObj.todayDate=system.Today();
        rtnObj.trlDtlList=trialDtlList;
        rtnObj.assetList=assetLists;
        return rtnObj;
    }

    @AuraEnabled
    public static void saveRecord(List<Asset> assestList,List<Contact> contactList,Trial__c trialObj,List<Trial_Detail__c> trlDtlList,List<Asset> deleteableList)
    {
        Id contactRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Site_Contact').getRecordTypeId();  
        //database.insert(contactList);      
        database.update(trialObj);    
        //database.update(trlDtlList);  
        database.upsert(assestList); 
        //List<Trial_Detail__c>  trlDtlList=new List<Trial_Detail__c>();
        if(!contactList.isEmpty())
        {
            for(Contact obj:contactList)
            {
                obj.RecordTypeId=contactRecordTypeId;
            }
            database.insert(contactList);   

            Map<String,String> conMap=new Map<String,String>();
            for(Contact obj:contactList)
            {
                conMap.put(obj.Trial_Ref_Id__c,obj.Id);
                // Trial_Detail__c tObj=new Trial_Detail__c();
                // tObj.Id=obj.Trial_Ref_Id__c;
                // tObj.Contact__c=obj.Id;
                // trlDtlList.add(tObj);
            }
            for(Trial_Detail__c obj:trlDtlList)
            {
                if(conMap.containsKey(obj.Id))
                {
                    obj.Contact__c=conMap.get(obj.Id);
                }
                
            }
        }                
        database.update(trlDtlList);   
        if(!deleteableList.isEmpty())
        {
            database.delete(deleteableList);
        }
    }
    @AuraEnabled
    public static List<statusOptions> getAssetOption()
    {
        List<statusOptions> options = new List<statusOptions>();
        Schema.DescribeFieldResult fieldResult = Asset.Status.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry f : ple)
        {
            statusOptions obj=new statusOptions();
            obj.label=f.getLabel();
            obj.value=f.getValue();
            options.add(obj);
            //options.add(new statusList(f.getLabel(), f.value()));
        }     
        system.debug('data= '+options);    
       return options;
    }
    public class statusOptions
    {
        @AuraEnabled public string label;  
        @AuraEnabled public string value;  
    }
    public class wrapperDetail
    {
        @AuraEnabled public Trial__c trialObj;
        @AuraEnabled public Date todayDate;       
        @AuraEnabled public List<Trial_Detail__c> trlDtlList;   
        @AuraEnabled public string recordTypeId;   
        @AuraEnabled public List<Asset> assetList;   
    }
}