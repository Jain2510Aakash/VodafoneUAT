trigger OpportunityTrigger on Opportunity (before insert,after insert,after update,before update) {
     OpportunityTriggerHandler obj = new  OpportunityTriggerHandler();
    if(Trigger.isBefore && Trigger.isInsert)
    { 
      System.debug('Before insert call>>>');  
      //obj.isBeforeExt(Trigger.new);  
    }
    if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate))
    {
      System.debug('After insert call>>>');   
      obj.isAfterUpdateExt(Trigger.new);  
    }    
    /*if(Trigger.isAfter && Trigger.isUpdate)
    {    
      obj.isAfterUpdateExt(Trigger.new);  
    }*/
    if(Trigger.isUpdate && Trigger.isBefore)
    {
        obj.beforeUpdateAction(trigger.New,trigger.oldmap);
        
    }
}