trigger OpportunityLineItemTrigger on OpportunityLineItem (after insert,after update) 
{
    if((trigger.isInsert) && trigger.isAfter)
    {
        OpportunityLineItemHandler.afterInsertAction(trigger.newMap);
    } 
}