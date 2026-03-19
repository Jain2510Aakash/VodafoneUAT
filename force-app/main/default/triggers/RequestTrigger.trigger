trigger RequestTrigger on Request__c (before insert, before update, after update) {

	if(Trigger.isBefore && Trigger.isInsert){
		RequestTriggerClass.generateTokens(Trigger.new);
	}
	if(Trigger.isBefore && Trigger.IsUpdate)
    {
        RequestTriggerClass.updateOwner(Trigger.new,Trigger.oldMap);
    }
   	if(Trigger.isAfter && Trigger.IsUpdate)
    {
        RequestTriggerClass.afterUpdateAction(Trigger.new,Trigger.oldMap);
    }
	/*if(Trigger.isBefore && Trigger.isUpdate){
		RequestTriggerClass.collectPostApprovalActions(Trigger.new);
		RequestTriggerClass.assignRequestToContractsTeamQueue(Trigger.new, Trigger.oldMap);
	}

	if(Trigger.isAfter && Trigger.isUpdate){
		RequestTriggerClass.processPostApprovalActions(Trigger.new);
		RequestTriggerClass.startContractsTeamDrawdownRequestApproval(Trigger.new, Trigger.oldMap);
	}*/

}