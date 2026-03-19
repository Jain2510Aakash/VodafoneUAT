@isTest
private class AttachmentTriggerTest {
	
	@isTest static void testCreateInvoice() {
                string  gsMsCustomerAccountRTID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();

         Account parentAccount = new Account(
            Name = 'Parent Account',
            Industry = 'Technology',
            //Team_Lead__c = teamLead2.Id  
            recordtypeid= gsMsCustomerAccountRTID
        );
        insert parentAccount;
		Customer_Contract__c contract = TestHelper.createContract(parentAccount);
		Request__c request = TestHelper.createAndInsertRequest(null, contract, null, parentAccount);

		Attachment attachment = new Attachment();
		attachment.Name = 'INVoice test';
		attachment.Body = Blob.valueOf('text');
		attachment.ParentId = request.Id;
		insert attachment;

		Request__c testRequest = [select Status__c from Request__c where Id = :request.Id];

		System.assertEquals('Disconnection Invoice Generated', testRequest.Status__c);
	}
	
}