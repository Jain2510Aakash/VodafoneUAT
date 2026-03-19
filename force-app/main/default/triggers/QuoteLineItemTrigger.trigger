trigger QuoteLineItemTrigger on QuoteLineItem (before insert,before update) 
{
    if((trigger.isInsert || trigger.isUpdate) && trigger.isBefore)
    {
        QuoteLineItemTriggerHandler.beforeInsertAction(trigger.New);
    }    	
}