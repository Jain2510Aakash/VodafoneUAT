trigger AttachmentTrigger on Attachment (after insert) {

	if(Trigger.isAfter && Trigger.isInsert){
		AttachmentTriggerClass.setRequestStatusToDisconnectionInvoiceGenerated(Trigger.new);
	}
}