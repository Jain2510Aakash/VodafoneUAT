trigger RequestDetailTrigger on Request_Detail__c (after insert,after update,before insert,before update) 
{
    if(trigger.isafter && (trigger.isinsert || trigger.isupdate))
    {
        RequestDetailTriggerHandler.calculateTotalSubsisdyAmount(trigger.new,trigger.oldmap);
    }
    if(trigger.isbefore && (trigger.isinsert || trigger.isupdate))
    {
        RequestDetailTriggerHandler.insertMSISDN(trigger.new,trigger.oldmap);
    }
    // if(trigger.isbefore && trigger.isupdate)
    // {
    //     RequestDetailTriggerHandler.insertMSISDN(trigger.new,trigger.oldmap);
    // }
    if(trigger.isafter && trigger.isupdate )
    {        
        RequestDetailTriggerHandler.updateMSISDN(trigger.oldmap,trigger.newmap);        
    }
}