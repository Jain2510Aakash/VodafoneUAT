public without sharing class TrialFeedbackController 
{
    @AuraEnabled
    public static opportunity getPersonalDetail(String recordId) 
    {
        List<Trial__c> trialList=[Select Id,Opportunity__c FROM Trial__c WHERE Id=:recordId];
        List<Opportunity> oppList=[SELECT Id,Name,Contact__r.LastName, Contact__r.FirstName, Contact__r.Phone, Contact__r.Email,
        Account.Name, Account.BillingCity, Account.BillingStreet, Account.BillingState, Account.BillingPostalCode, Account.BillingCountry FROM Opportunity WHERE Id=:trialList[0].Opportunity__c];
        return oppList[0];
    }

    @AuraEnabled
    public static Boolean getTrialStatus(String recordId) 
    {
        List<Trial__c> trialList=[Select Id,Status__c FROM Trial__c WHERE Id=:recordId AND Status__c='Feedback Sent'];
        return trialList.isEmpty();
    }
    @AuraEnabled
    public static String updateTrialRecord(Trial__c obj) 
    {
        system.debug('obj>'+obj);
        if(obj != null)
        {
            if(obj.Please_tell_us_about_the_overall_feedbac__c=='Positive')
            {
                obj.Status__c='Feedback Positive';
            }
            else {
                obj.Status__c='Feedback Negative'; 
            }
            database.update(obj);
            return obj.Id;
        }
        return null;
    }
    
}