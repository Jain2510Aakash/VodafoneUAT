trigger ContactTrigger on Contact (After insert,after update,before update) {
 if(trigger.isinsert){
     if(!system.isbatch() && !system.isfuture())
         ContactTriggerHandler.onAfterInsert(trigger.new);
      
    }
    if(trigger.isafter && trigger.isUpdate && !system.isbatch() && !system.isfuture() ){ ContactTriggerHandler.updateBilllingProfile(trigger.oldmap,trigger.newmap);
    }
    if(trigger.isbefore && trigger.isUpdate && !system.isbatch() && !system.isfuture() ){ContactTriggerHandler.updateSyncStatusMS(trigger.new);
    }
}