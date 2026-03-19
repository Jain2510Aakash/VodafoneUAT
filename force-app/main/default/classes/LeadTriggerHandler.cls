/* 
Created By          : 
Created On          : 
@description        : 
Test Class          : This test class covered LeadTriggerHandlerTest(79%).

Modification log --
Modified By         : Girikon ()
Modified On         : Dec , 2023
@description        : I have written the all test method.
*/
public class LeadTriggerHandler 
{
    public void beforeUpdateAction(List<Lead> newList, Map<Id,Lead> oldMap)        
    {
        system.debug('Test');
        List<Lead> leadList=new List<Lead>();
        List<Lead> leadWithOwnerList=new List<Lead>();
        Set<String> setOfLeadId=new Set<String>();
         Set<String> setOfOwnerId=new Set<String>();
        for(lead obj:newList)
        {
            if(obj.Status!=oldMap.get(obj.Id).Status && obj.Status=='Working' && oldMap.get(obj.Id).Status=='New')
            {
                system.debug('Test 1');
                leadList.add(obj);
                setOfLeadId.add(obj.Id);
            }
            if(obj.OwnerId != oldMap.get(obj.Id).OwnerId && obj.Team_Lead__c!=null  && obj.Team_Lead__c!=obj.OwnerId)
            {
                leadWithOwnerList.add(obj);
                setOfOwnerId.add(obj.OwnerId);
            }
        }
        if(!setOfLeadId.IsEmpty())
        {
            system.debug('Test 2');
            checkValidation(leadList,setOfLeadId);
        }
        if(!leadWithOwnerList.isEmpty())
        {
            //checkOwnerValidation(leadWithOwnerList,setOfOwnerId);
        }
    }
    
    public void checkValidation(List<Lead> leadList,Set<String> setOfLeadId)
    {
		Map<String,Boolean>	leadTaskMap=getLeadTask(setOfLeadId);
        Map<String,Boolean>	leadEvantMap=getLeadEvents(setOfLeadId);
        for(Lead obj:leadList)
        {
            system.debug('Test task 2= '+leadTaskMap);
            system.debug('Test event 2= '+ leadEvantMap);
            system.debug('Test task 3= '+ leadTaskMap.containsKey(obj.Id));
            system.debug('Test task 3'+ leadEvantMap.containsKey(obj.Id));
        	if(leadTaskMap.isEmpty() && leadEvantMap.isEmpty() && !leadTaskMap.containsKey(obj.Id) && !leadEvantMap.containsKey(obj.Id))
            {
                obj.addError('Please ensure if there is at least one record for Activity Log before updating the stage');
            }
        }
    }
    public static Map<String,Boolean> getLeadTask(Set<String> setOfLeadId) 
    {
        Map<String,Boolean> leadTaskMap=new Map<String,Boolean>(); 
        List<Task> taskList= [SELECT Id, Subject,WhoId, ActivityDate,CallType, Status,taskSubType, Description FROM Task WHERE WhoId IN : setOfLeadId AND Subject!='Lead Assign to Account Manager' ORDER BY ActivityDate DESC];
        for(Task obj:taskList)
        {
            leadTaskMap.put(obj.WhoId,true);
        }
        return leadTaskMap;
    } 
    public static Map<String,Boolean> getLeadEvents(Set<String> setOfLeadId) 
    {
        Map<String,Boolean> leadEvantMap=new Map<String,Boolean>();
        List<Event> leadEvents = [SELECT Id,WhoId,Subject, StartDateTime, EndDateTime, Location, Description FROM Event WHERE WhoId IN :setOfLeadId ORDER BY StartDateTime DESC];        
        for(Event obj:leadEvents)
        {
            leadEvantMap.put(obj.WhoId,true);
        }
        return leadEvantMap;
    }    
    
    public static void checkOwnerValidation(List<Lead> leadList,Set<String> setOfOwnerId)
    {
        Map<Id,User> usersMap = New Map<Id,User>([SELECT Id, Name, ManagerId FROM User WHERE Id IN :setOfOwnerId ]);
        for(lead obj:leadList)
        {
            if(usersMap.containsKey(obj.OwnerId) &&  (usersMap.get(obj.OwnerId).ManagerId ==null || usersMap.get(obj.OwnerId).ManagerId !=obj.Team_Lead__c))
            {
                obj.addError('You can only assign to your own account manager');
            }
        }
    }
}