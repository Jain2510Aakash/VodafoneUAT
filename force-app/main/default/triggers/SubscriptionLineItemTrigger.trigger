/*
Created By          : Girikon (Rohit Dua)
Created On          : Oct 25, 2023
@description        : 
Test Class          : 

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Oct 28, 2023
@description        : Added after update event.
*/
trigger SubscriptionLineItemTrigger on Subscription_Line_Item__c (before update,after insert, after update) {
     if(trigger.isAfter && trigger.isInsert){
         if(!System.isBatch ()   ){
         String JsonDST= SubscriptionLineItemHandler.onAfterInsert(trigger.new);
         }
         SubscriptionLineItemHandler.createBillingInvoice(trigger.new);
        //system.debug('JsonDST@@@@ : '+JsonDST);
    }
    
    if(trigger.isBefore && trigger.isUpdate){
       //SubscriptionLineItemHandler.createBillingInvoice(trigger.new); 
       SubscriptionLineItemHandler.onBeforeUpdate(trigger.newmap, trigger.oldmap);
        SubscriptionLineItemHandler.cancelUpdate(trigger.newmap, trigger.oldmap);
        SubscriptionLineItemHandler.createBillingInvoiceForOneTimeOnly(trigger.newmap, trigger.oldmap);
    }    
    // Set<Id> ids = new Set<Id>();
    // if(trigger.isAfter && trigger.isUpdate)
    // {
    //     for(Subscription_Line_Item__c sub: trigger.new)
    //     {
    //         if(sub.SubscriptionId__c != Null)
    //         {
    //             ids.add(sub.Id);
    //         }
    //     }
    //     if(!ids.isEmpty())
    //     {
    //         UpdateMicrosoftStatus.updateStatus(JSON.serialize(ids));
    //     }
    // }
}