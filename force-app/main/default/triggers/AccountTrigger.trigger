trigger AccountTrigger on Account (before insert, after insert, before update, after update) {
    if (Trigger.isafter && trigger.isinsert) {
        if(AccountTriggerHandler.isFirstTime)
        {
            AccountTriggerHandler.isFirstTime = false;
            AccountTriggerHandler.insertAccountWithAutoString(trigger.newmap);
            //AccountTriggerHandler.createResellerPB(trigger.newmap);
            //AccountTriggerHandler.createPBEForReseller(trigger.newmap);
        }
    }
    if(Trigger.isafter && trigger.isupdate){
     if(AccountTriggerHandler.isFirstTime && !system.isbatch() && !system.isfuture())
        {   
            system.debug('triggercalled');
         
         //AccountTriggerHandler.updateIsTriggerRunning(trigger.oldmap,trigger.newmap);   
         AccountTriggerHandler.UpdateOwner(trigger.oldmap,trigger.newmap);   
         AccountTriggerHandler.updateResellerPBEntries(trigger.newmap, trigger.oldmap);
         AccountTriggerHandler.updateCompanyName(trigger.oldmap,trigger.newmap );
            AccountTriggerHandler.isFirstTime = false;
         
        }
    }
}