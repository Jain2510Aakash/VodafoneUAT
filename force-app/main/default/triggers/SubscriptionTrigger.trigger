trigger SubscriptionTrigger on Subscription__c (after Insert) {
    if(trigger.isAfter){
        String JsonDST= SubscriptionTriggerHandler.onAfterInsert(trigger.new);
        system.debug('JsonDST@@@@ : '+JsonDST);
    }
}