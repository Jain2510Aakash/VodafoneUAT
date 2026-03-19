trigger TrialTrigger on Trial__c (before update) 
{
    /*TrialTriggerHandler obj = new TrialTriggerHandler();
if(Trigger.isAfter && Trigger.isUpdate){
obj.isFeedbackReceived(Trigger.newMap, Trigger.OldMap);
}*/
    // Create a map that stores all the objects that require editing 
    Map<Id, Trial__c> approvalStatements = new Map<Id, Trial__c>{};            
    for(Trial__c inv: trigger.new)
    {
        // Put all objects for update that require a comment check in a map,
        // so we only have to use 1 SOQL query to do all checks        
        if (inv.Approval_Comment_Check__c == 'Requested')
        { 
            approvalStatements.put(inv.Id, inv);
            // Reset the field value to null, 
            // so that the check is not repeated,
            // next time the object is updated
            inv.Approval_Comment_Check__c = null; 
        }
    }  
    
    System.debug('approvalStatements.isEmpty()>>>'+approvalStatements);  
    if (!approvalStatements.isEmpty())  
    {
        // Get the most recent process instance for the approval.
        // If there are some approvals to be reviewed for approval, then
        // get the most recent process instance for each object.
        List<Id> processInstanceIds = new List<Id>{};            
        for (Trial__c invs : [SELECT (SELECT ID FROM ProcessInstances ORDER BY CreatedDate DESC LIMIT 1) FROM Trial__c WHERE ID IN :approvalStatements.keySet()])
        {
            processInstanceIds.add(invs.ProcessInstances[0].Id);
        }
        System.debug('processInstanceIds>>>'+processInstanceIds);  
        
        // Now that we have the most recent process instances, we can check
        // the most recent process steps for comments.
        Map<String,String> mapOfTrialAndComment = new Map<String,String>();  
        for (ProcessInstance pi : [SELECT TargetObjectId, (SELECT Id, StepStatus, Comments FROM Steps ORDER BY CreatedDate DESC LIMIT 1 )
                                   FROM ProcessInstance WHERE Id IN :processInstanceIds ORDER BY CreatedDate DESC])
        {
            System.debug('pi.Steps[0].Comments>>>'+pi.Steps[0].Comments);
            System.debug('TargetObjectId>>>'+pi.TargetObjectId);
            mapOfTrialAndComment.put(pi.TargetObjectId,pi.Steps[0].Comments);            
            //System.debug('After update trial with rejected reason>>>'+obj.Approval_Comment__c);
            // update obj;
            // If no comment exists, then prevent the object from saving.                 
            if ((pi.Steps[0].Comments == null || pi.Steps[0].Comments.trim().length() == 0))
            {
                approvalStatements.get(pi.TargetObjectId).addError('Please provide a reason ' + 'for your approval / rejection!');
            }
        } 
        for(Trial__c inv1: trigger.new)
        {
            //Trial__c obj = new Trial__c();
            //obj.Id=inv1.TargetObjectId;
            if(mapOfTrialAndComment.containsKey(inv1.Id)){
                inv1.Approval_Comment__c=mapOfTrialAndComment.get(inv1.Id);
            }
            
        }    
    }
}