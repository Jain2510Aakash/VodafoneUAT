trigger UsageTrigger on Usage__c (after insert, after delete) {

	if(Trigger.isAfter && Trigger.isInsert){
		UsageTriggerClass.countMonths(Trigger.new);
	}

	if(Trigger.isAfter && Trigger.isDelete){
		UsageTriggerClass.countMonths(Trigger.old);
	}
}