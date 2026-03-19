trigger LeadTrigger on Lead (before update) 
{
    if(Trigger.isUpdate && Trigger.isBefore)
    {
        LeadTriggerHandler obj = new LeadTriggerHandler();
        obj.beforeUpdateAction(trigger.New,trigger.oldmap);
    }
}