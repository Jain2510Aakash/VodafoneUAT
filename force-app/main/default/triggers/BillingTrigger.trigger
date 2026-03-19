trigger BillingTrigger on Billing__c (before insert, after insert, after delete, after undelete) {

	if(Trigger.isBefore && Trigger.isInsert){
		BillingTriggerClass.setBanIds(Trigger.new);
	}

	if(Trigger.isAfter && Trigger.isInsert){
		BillingTriggerClass.aggregate(Trigger.new);
	}

	if(Trigger.isAfter && Trigger.isDelete){
		BillingTriggerClass.deleteFromAggregate(Trigger.old);
	}

	if(Trigger.isAfter && Trigger.isUndelete){
		BillingTriggerClass.aggregate(Trigger.new);
	}
}