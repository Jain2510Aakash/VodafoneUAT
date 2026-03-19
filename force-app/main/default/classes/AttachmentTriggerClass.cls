public with sharing class AttachmentTriggerClass {

	public static void setRequestStatusToDisconnectionInvoiceGenerated(List<Attachment> attachments){
		Set<Id> requestIds = new Set<Id>();
		for(Attachment attachment:attachments){
			String attachmentName_lower = attachment.Name.toLowerCase();
			if(attachment.ParentId.getSobjectType()==Request__c.getSobjectType() && attachmentName_lower.startsWith('invoice')){
				requestIds.add(attachment.ParentId);
			}
		}

		List<Request__c> requestsToUpdate = [select Status__c from Request__c where Id in :requestIds];

		System.debug('requestsToUpdate = '+requestsToUpdate.size());

		if(!requestsToUpdate.isEmpty()){
			for(Request__c request:requestsToUpdate){
				request.Status__c = 'Disconnection Invoice Generated';
			}
			update requestsToUpdate;
		}
	}
}