/*
Created By          : Prashant Sharma
Created On          : Sep 06, 2023
@description        : This Class for written opportunity Owner and ICT Sales executive field value population
Test Class          : OpportunityTriggerHandlerTest(93%)

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 06, 2023
@description        : I have added the test class coverage only.
*/
public class OpportunityTriggerHandler 
{    
    //Commented by Mohd Sahil(Dec 06, 2023). Note:Rakesh Told me that.
    /* public void isBeforeExt(List<Opportunity> lstOfOpportunity)
    {
        String ictRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('ICT').getRecordTypeId();        
        Set<String> setOfAccount = new Set<String>();
        for(Opportunity opp : lstOfOpportunity)
        {
            if((opp.AccountId!=null))
            {
                setOfAccount.add(opp.AccountId); 
            } 
        }
        System.debug('setOfAccount>>'+setOfAccount);
        Map<String,Opportunity> mapOfAccountRelatedOpportunity = new Map<String,Opportunity>();
        List<Opportunity> lstOfPreviousRelatedOpportuntiy;
        if(setOfAccount!=null)
        {
            lstOfPreviousRelatedOpportuntiy = [Select Id,Name,OwnerId,ICT_Sales_Executive__c,Team_Lead__c,RecordTypeId,Industry__c,AccountId,Is_Originated_From_Lead_Conversion__c from Opportunity where AccountId IN :setOfAccount ORDER BY LastModifiedDate DESC limit 1];            
            System.debug('Entry 1>>'+lstOfPreviousRelatedOpportuntiy);
            for(Opportunity opp : lstOfPreviousRelatedOpportuntiy)
            {
                mapOfAccountRelatedOpportunity.put(opp.AccountId,opp);
            }
        }
        System.debug('mapOfAccountRelatedOpportunity>>'+mapOfAccountRelatedOpportunity);
        for(Opportunity Opp : lstOfOpportunity)
        {            
            if(mapOfAccountRelatedOpportunity.ContainsKey(Opp.AccountId))
            { 
                System.debug('Entry 3'+mapOfAccountRelatedOpportunity.get(Opp.AccountId).OwnerId);
                System.debug('Entry 4'+mapOfAccountRelatedOpportunity.get(Opp.AccountId).ICT_Sales_Executive__c);                           
                Opp.OwnerId=mapOfAccountRelatedOpportunity.get(Opp.AccountId).OwnerId;
                Opp.Team_Lead__c=mapOfAccountRelatedOpportunity.get(Opp.AccountId).Team_Lead__c;
                if((mapOfAccountRelatedOpportunity.get(Opp.AccountId).ICT_Sales_Executive__c!=null) && (Opp.RecordTypeId==ictRecordTypeId)){
                    Opp.ICT_Sales_Executive__c=mapOfAccountRelatedOpportunity.get(Opp.AccountId).ICT_Sales_Executive__c; 
                }					  
            }
        }   
    }*/
    
    public void isAfterUpdateExt(List<Opportunity> lstOfOpportunity)
    {
        System.debug('After update call..>>>>');
        //List<Opportunity> lstOfAccountRelatedOpportunity = [Select Id,Name,OwnerId,Industry__c,ICT_Sales_Executive__c,AccountId,Is_Originated_From_Lead_Conversion__c    from Opportunity where Id='006BI000007UWCvYAO'];
        //System.debug('lstOfAccountRelatedOpportunity>>'+lstOfAccountRelatedOpportunity);
        List<OpportunityShare> oppShares = new List<OpportunityShare>();
        for(Opportunity Opp : lstOfOpportunity){
            System.debug('lstOfAccountRelatedOpportunity 1>>'+Opp.ICT_Sales_Executive__c);
            if((Opp.ICT_Sales_Executive__c!=null))
            {
                System.debug('Under 1>>');
                OpportunityShare myObject  = new OpportunityShare();
                myObject.OpportunityId = Opp.Id;
                myObject.UserOrGroupId = Opp.ICT_Sales_Executive__c;
                myObject.OpportunityAccessLevel = 'Edit';
                oppShares.add(myObject);
                //myObject.RowCause = Schema.MyCustomObject__Share.RowCause.Manual;
            } 
            if(Opp.Line_Manager__c!=null)
            {
                OpportunityShare myObject  = new OpportunityShare();
                myObject.OpportunityId = Opp.Id;
                myObject.UserOrGroupId = Opp.Line_Manager__c;
                myObject.OpportunityAccessLevel = 'Read';
                oppShares.add(myObject);
            }
        }
        Database.SaveResult[] result = Database.insert(oppShares, false);
        System.debug('Results>>>'+result);   
    }
    
    public void beforeUpdateAction(List<Opportunity> newList, Map<Id,Opportunity> oldMap)        
    {
        List<Opportunity> OppList=new List<Opportunity>();
        Set<String> setOfOppId=new Set<String>();
        Set<String> setOfOwnerId=new Set<String>();
        
        for(Opportunity obj:newList)
        {
            system.debug('Test one');
            if(obj.StageName!=oldMap.get(obj.Id).StageName && obj.StageName=='Proposal/Quote' && oldMap.get(obj.Id).StageName=='Requirements Gathering')
            {
                OppList.add(obj);
                setOfOppId.add(obj.Id);
            } 
            
        }
        if(!setOfOppId.IsEmpty())
        {
            system.debug('Test 2');
            checkValidation(OppList,setOfOppId);
        }
    }
    
    public void checkValidation(List<Opportunity> oppList,Set<String> setOfOppId)
    {
        Map<String,Boolean>	oppTaskMap=getOppTask(setOfOppId);
        Map<String,Boolean>	oppEvantMap=getOppEvents(setOfOppId);
        for(Opportunity obj:oppList)
        {
            system.debug('Test task 2= '+oppTaskMap);
            system.debug('Test event 2= '+ oppEvantMap);
            system.debug('Test task 3= '+ oppTaskMap.containsKey(obj.Id));
            system.debug('Test task 3'+ oppEvantMap.containsKey(obj.Id));
            if(oppTaskMap.isEmpty() && oppEvantMap.isEmpty() && !oppTaskMap.containsKey(obj.Id) && !oppEvantMap.containsKey(obj.Id))
            {
                obj.addError('Please ensure if there is at least one Email Sent for Activity Log before updating the stage');
            }
            
        }
    }
    
    public static Map<String,Boolean> getOppTask(Set<String> setOfOppId) 
    {
        Map<String,Boolean> OppTaskMap=new Map<String,Boolean>(); 
        List<Task> taskList= [SELECT Id, Subject,WhatId, ActivityDate,CallType, Status,taskSubType, Description FROM Task WHERE WhatId IN : setOfOppId  ORDER BY ActivityDate DESC];
        for(Task obj:taskList)
        {
            oppTaskMap.put(obj.WhatId,true);
        }
        return oppTaskMap;
    } 
    public static Map<String,Boolean> getOppEvents(Set<String> setOfOppId) 
    {
        Map<String,Boolean> oppEvantMap=new Map<String,Boolean>();
        List<Event> oppEvents = [SELECT Id,WhatId,Subject, StartDateTime, EndDateTime, Location, Description FROM Event WHERE WhatId IN :setOfOppId ORDER BY StartDateTime DESC];        
        for(Event obj:oppEvents)
        {
            oppEvantMap.put(obj.WhatId,true);
        }
        return oppEvantMap;
    }    
    
}