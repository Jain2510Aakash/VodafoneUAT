trigger UserTrigger on User (after insert) {
 if(trigger.isafter && trigger.isinsert){
     if(!system.isbatch() && !system.isfuture())
         UserTriggerHandler.onAfterInsert(trigger.new);
         
    }
}