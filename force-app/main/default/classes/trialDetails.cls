/* 
Created By          : 
Created On          : 
@description        : 
Test Class          : trialDetailsTest(91%)

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 08, 2023
@description        : I have added the test class coverage only.
*/
public without sharing class trialDetails 
{
    @AuraEnabled
    public static List<Trial__c> getTrialList(String recordId)    
    {
        List<Trial__c> trialList=[SELECT Id,RecordType.Name, Name, Start_Date__c, Service_Description__c, Number_of_days__c, Contact__r.FirstName,Contact__r.LastName, Trial_Request_Date__c, Status__c, End_Date__c, Trial_Type__c, Opportunity__c,Extension_Available__c,Trial__c FROM Trial__c WHERE Opportunity__c=:recordId order by createdDate ASC];
        return trialList;
    }
    @AuraEnabled
    public static void saveDetails(Trial__c trialObj,List<Trial_Detail__c> trialsList)    
    {
        Opportunity opportunity=[Select id,AccountId,Account.BillingStreet, Account.BillingCity, Account.BillingState, Account.BillingCountry, Account.BillingPostalCode,Name,Contact__c,RecordType.Name,OwnerId, Owner.Name from Opportunity where Id=:trialObj.Opportunity__c];
        List<OpportunityContactRole> contactRoleList=[SELECT Id, OpportunityId,ContactId, Role FROM OpportunityContactRole WHERE OpportunityId =: trialObj.Opportunity__c AND Role='Authorized Signatory'];
        Id recordTypeId = Schema.SObjectType.Trial__c.getRecordTypeInfosByDeveloperName().get(opportunity.RecordType.Name).getRecordTypeId();              
        trialObj.Account__c=opportunity.AccountId;
        trialObj.RecordtypeId=recordTypeId;
        trialObj.Contact__c = opportunity.Contact__c;
        trialObj.Service_Type__c = opportunity.RecordType.Name;
        string address='';
        if(String.isNotBlank(opportunity.Account.BillingStreet))
        {
            address=address+opportunity.Account.BillingStreet;
        }
        if(String.isNotBlank(opportunity.Account.BillingState))
        {
            address=address+', '+opportunity.Account.BillingState;
        }
        if(String.isNotBlank(opportunity.Account.BillingCity))
        {
            address=address+', '+opportunity.Account.BillingCity;
        }
        if(String.isNotBlank(opportunity.Account.BillingPostalCode))
        {
            address=address+', '+opportunity.Account.BillingPostalCode;
        }
        if(String.isNotBlank(opportunity.Account.BillingCountry))
        {
            address=address+', '+opportunity.Account.BillingCountry;
        }
        trialObj.Billing_Address__c =address;
        trialObj.Account_owner__c = opportunity.OwnerId;
        trialObj.Accowner_Name__c = opportunity.Owner.Name;
        for(OpportunityContactRole conObj:contactRoleList)
        {
            if(trialObj.First_Authorized_Signatory__c==null)
            {
                trialObj.First_Authorized_Signatory__c =conObj.ContactId;
            }
            else
            {
                trialObj.Second_Authorized_Signatory__c=conObj.ContactId;
            }
        }
        DataBase.insert(trialObj);
        if(String.isNotBlank(trialObj.Trial__c))
        {
            Trial__c tObj=new Trial__c();
            tObj.Id=trialObj.Trial__c;
            tObj.Extension_Available__c=false;
            DataBase.update(tObj);
        }
        if(!trialsList.isEmpty())
        {
            for(Trial_Detail__c obj:trialsList)
            {                
                obj.Trial__c=trialObj.Id;
                obj.Service_Type__c=opportunity.RecordType.Name;
            }
            DataBase.upsert(trialsList);
        }
    }
    @AuraEnabled
    public static wrapperDetail getRecordType(String recordId)
    {
        wrapperDetail rtnObj=new wrapperDetail();
        Opportunity obj=[Select Id,AccountId,StageName,Authorized_Signatory_Sent__c,OwnerId,Name,Trial_Request_Date__c,RecordType.Name,
        (Select Id,Status__c From Trials__r WHERE Status__c NOT IN ('Rejected By Customer','Rejected By HOD')),
        (Select OpportunityId From OpportunityContactRoles WHERE Contact.RecordType.DeveloperName='Authorized_Signatory'),
        (Select Id From Praposal_Requests__r WHERE Status__c IN ('Sent to Customer','Accept By Customer','Reject By Customer')),
        (Select id from Quotes where Status IN ('Presented', 'Accepted','Denied'))
        FROM Opportunity WHERE Id=:recordId];  
        rtnObj.recordType=obj.RecordType.Name;
        rtnObj.isAccess=true;
        rtnObj.diabledAddBtn=true;
        rtnObj.AccountId=obj.AccountId;
        if(obj.StageName=='Trial' && obj.Authorized_Signatory_Sent__c && !obj.OpportunityContactRoles.isEmpty() && (!obj.Praposal_Requests__r.isEmpty()|| !obj.Quotes.isEmpty()) && obj.Trials__r.isEmpty())
        {
            rtnObj.diabledAddBtn=false;
        }
        if(UserInfo.getUserId() !=obj.OwnerId)
        {
            rtnObj.isAccess=false;
            //rtnObj.diabledAddBtn=true;
        }
        rtnObj.requestDate=obj.Trial_Request_Date__c;
        if(!obj.Trials__r.isEmpty())
        {
            rtnObj.isExtension=obj.Trials__r.size()>2?false:true;
        }
        return rtnObj;
    }
    @AuraEnabled
    public static List<Trial_Detail__c> getTrialsDtlList(String recordId)
    {
        List<Trial_Detail__c> rtnList=[Select Id,Name,Mobile_Number__c,User_Name__c,Sim_Serial__c,Sub_Category__c,Quantity__c,Description__c,Account__c,Product__c,Trial__c,Service_Type__c,Product__r.Name FROM Trial_Detail__c WHERE Trial__c=:recordId];
        return rtnList;
    }
    @AuraEnabled
    public static void saveTrialsDetails(List<Trial_Detail__c> trialsList)    
    {
        if(!trialsList.isEmpty())
        {
            DataBase.upsert(trialsList);
        }
    }
    @AuraEnabled
    public static void deleteRecord(Trial_Detail__c trialsObj)    
    {
        DataBase.delete(trialsObj);
    }

    @AuraEnabled  
    public static List<sobject> findRecords(String searchKey, String objectName,String familyType,String category) 
    {  
      string searchText = '\'' + String.escapeSingleQuotes(searchKey) + '%\'';  
      string query = 'SELECT Id, Name FROM ' +objectName+ ' WHERE Name LIKE '+searchText+' AND Family=\''+ familyType+'\' AND Trial_Applicable__c=true';  
      if(familyType=='ICT')
      {
        query+=' AND Category__c=\''+category+'\'';
      }
      System.debug('query= '+query);
      return Database.query(query);  
    }  
    @AuraEnabled
    public static List<Account> getSiteOption(String accountId)
    {
        List<Account> accList=[SELECT Id,Name,BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry FROM Account WHERE ParentId  = : accountId];
        return accList;
    }
    @AuraEnabled
    public static void sendForFeedback(String recordId)
    {
        List<Trial__c> trialList=[Select Id,Status__c,Opportunity__r.Owner.Email,Opportunity__r.Contact__c,Opportunity__r.Line_Manager__c,Opportunity__r.Line_Manager__r.Email,Opportunity__r.Team_Lead__r.Email,Opportunity__r.Team_Lead__c,Opportunity__r.ICT_Sales_Executive__r.Email,Opportunity__r.ICT_Sales_Executive__c FROM Trial__c WHERE id = :recordId];
        sendFeedbackEmail(trialList[0]);
    }
    public static void sendFeedbackEmail(Trial__c obj)
    {
        system.debug('entry2');
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'Trial_Feedback' limit 1];       
        // Instantiate an Email object
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        // Set the email template ID
        email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID
        email.setTargetObjectId(obj.Opportunity__r.Contact__c);
        email.setSaveAsActivity(false); // If you don't want to save the email as an activity
        email.setWhatId(obj.id);
        List<String> ccList=new List<String>();
        ccList.add(obj.Opportunity__r.Line_Manager__r.Email);
        ccList.add(obj.Opportunity__r.Team_Lead__r.Email);
        ccList.add(obj.Opportunity__r.Owner.Email);                
        if(obj.Opportunity__r.ICT_Sales_Executive__c!=null)
        {
            ccList.add(obj.Opportunity__r.ICT_Sales_Executive__r.Email);
        }
        email.setCCAddresses(ccList);
        
        mails.add(email);
        
        // Send the email
        Messaging.SendEmailResult[] results = Messaging.sendEmail(mails); 
        if(obj.Status__c!='Feedback Sent')
        {
            obj.Status__c='Feedback Sent';
            database.update(obj);
        }
    }


     @InvocableMethod(label='Sent Trial To Customer' description='Sent Trial to Customer')
    public static void sendTrialStartToCustomer(List<InputVariables> request)
    {
        List<Trial__c> trialList=[Select Id,Status__c,Opportunity__r.Owner.Email,Opportunity__r.Contact__c,Opportunity__r.Line_Manager__c,Opportunity__r.Line_Manager__r.Email,Opportunity__r.Team_Lead__r.Email,Opportunity__r.Team_Lead__c,Opportunity__r.ICT_Sales_Executive__r.Email,Opportunity__r.ICT_Sales_Executive__c FROM Trial__c WHERE id = :request[0].currentTrialId];
        sendStartTrialEmail(trialList[0]);
    }
    public static void sendStartTrialEmail(Trial__c obj)
    {
        system.debug('entry2');
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'Notification_To_Customer_For_Trial_Start' limit 1];       
        // Instantiate an Email object
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        // Set the email template ID
        email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID
        email.setTargetObjectId(obj.Opportunity__r.Contact__c);
        email.setSaveAsActivity(false); // If you don't want to save the email as an activity
        email.setWhatId(obj.id);
        List<String> ccList=new List<String>();
        ccList.add(obj.Opportunity__r.Line_Manager__r.Email);
        ccList.add(obj.Opportunity__r.Team_Lead__r.Email);
        ccList.add(obj.Opportunity__r.Owner.Email);                
        if(obj.Opportunity__r.ICT_Sales_Executive__c!=null)
        {
            ccList.add(obj.Opportunity__r.ICT_Sales_Executive__r.Email);
        }
        email.setCCAddresses(ccList);
        
        mails.add(email);
        
        // Send the email
        Messaging.SendEmailResult[] results = Messaging.sendEmail(mails); 
    }
    public class InputVariables
    {
        @InvocableVariable
        public List<String> currentTrialId;   
    }
    public class wrapperDetail
    {
        @AuraEnabled public String recordType;
        @AuraEnabled public Boolean diabledAddBtn;       
        @AuraEnabled public Date requestDate;   
        @AuraEnabled public Boolean isAccess;  
        @AuraEnabled public Boolean isExtension;   
        @AuraEnabled public String AccountId;
    }
}