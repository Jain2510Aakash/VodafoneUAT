@isTest
private class DisconnectionRequestControllerTest {
	
	@isTest static void testConstructorError_1() {
		DisconnectionRequestController controller = new DisconnectionRequestController();
		System.assert(controller.errorState);

		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('Request Id was not provided')){
				messageExists = true;
			}
		}
		system.assert(messageExists);
	}
	
	@isTest static void testConstructorError_2() {
		ApexPages.currentPage().getParameters().put('id', 'something');
		DisconnectionRequestController controller = new DisconnectionRequestController();
		System.assert(controller.errorState);

		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('Request token was not provided')){
				messageExists = true;
			}
		}
		system.assert(messageExists);
	}
	
	@isTest static void testConstructorError_3() {
		ApexPages.currentPage().getParameters().put('id', 'something');
		ApexPages.currentPage().getParameters().put('t', 'something');
		DisconnectionRequestController controller = new DisconnectionRequestController();
		System.assert(controller.errorState);

		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('Failed to find request')){
				messageExists = true;
			}
		}
		system.assert(messageExists);
	}
	
	@isTest static void testConstructorError_4() {
		Request__c rq = TestHelper.createAndInsertRequest(null, null, null, null);
		Request__c request = [select Generated_Token__c from Request__c where Id = :rq.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);
		DisconnectionRequestController controller = new DisconnectionRequestController();
		System.assert(controller.errorState);

		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('Request is not pending customer complete form')){
				messageExists = true;
			}
		}
		system.assert(messageExists);
	}
	
	@isTest static void testConstructor() {
		Request__c rq = TestHelper.createRequest(null, null, null, null);
		rq.Status__c = 'Pending_customer_complete_form';
		insert rq;

		Request__c request = [select Generated_Token__c from Request__c where Id = :rq.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);
		
		DisconnectionRequestController controller = new DisconnectionRequestController();
		System.assert(!controller.errorState);
	}
	
	@isTest static void testSubmitError_1() {
		Request__c rq = TestHelper.createRequest(null, null, null, null);
		rq.Status__c = 'Pending_customer_complete_form';
		insert rq;

		Request__c request = [select Generated_Token__c from Request__c where Id = :rq.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);
		
		DisconnectionRequestController controller = new DisconnectionRequestController();
		controller.submitDisconnectionRequest();

		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('Please enter at least one MSISDN number')){
				messageExists = true;
			}
		}
		system.assert(messageExists);
	}
	
	@isTest static void testSubmitError_2() {
		Request__c rq = TestHelper.createRequest(null, null, null, null);
		rq.Status__c = 'Pending_customer_complete_form';
		insert rq;

		Request__c request = [select Generated_Token__c from Request__c where Id = :rq.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);
		
		DisconnectionRequestController controller = new DisconnectionRequestController();
		controller.msisdn_1 = '1';
		controller.msisdn_2 = '2';
		controller.msisdn_3 = '3';
		controller.msisdn_4 = '4';
		controller.msisdn_5 = '5';
		controller.msisdn_6 = '6';
		controller.msisdn_7 = '7';
		controller.msisdn_8 = '8';
		controller.msisdn_9 = '9';
		controller.msisdn_10 = '10';
		controller.msisdn_11 = '11';
		controller.msisdn_12 = '12';
		controller.submitDisconnectionRequest();

		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('Unknown MSISDN numbers: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12')){
				messageExists = true;
			}
		}
		system.assert(messageExists);
	}
	
	@isTest static void testSubmitError_3() {
		Account account = TestHelper.createAccount();
		BAN__c ban = TestHelper.createBAN(account);
		MSISDN__c msisdn = TestHelper.createMSISDN(ban);

		Request__c rq = TestHelper.createRequest(null, null, ban, account);
		rq.Status__c = 'Pending_customer_complete_form';
		insert rq;

		Request__c request = [select Generated_Token__c from Request__c where Id = :rq.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);


		DisconnectionRequestController controller = new DisconnectionRequestController();
		controller.msisdn_3 = 'testMSISDNName';
		controller.submitDisconnectionRequest();

		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('Please select request for')){
				messageExists = true;
			}
		}
		system.assert(messageExists);
	}
	
	@isTest static void testSubmitError_4() {
		Account account = TestHelper.createAccount();
		BAN__c ban = TestHelper.createBAN(account);
		MSISDN__c msisdn = TestHelper.createMSISDN(ban);

		Request__c rq = TestHelper.createRequest(null, null, ban, account);
		rq.Status__c = 'Pending_customer_complete_form';
		insert rq;

		Request__c request = [select Generated_Token__c from Request__c where Id = :rq.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);


		DisconnectionRequestController controller = new DisconnectionRequestController();
		controller.msisdn_3 = 'testMSISDNName';
		controller.request.Request_For__c = 'Disconnection';
		controller.submitDisconnectionRequest();

		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('Please select reason for disconnection')){
				messageExists = true;
			}
		}
		system.assert(messageExists);
	}
	
	@isTest static void testSubmit() {
		Account account = TestHelper.createAccount();
		BAN__c ban = TestHelper.createBAN(account);
		MSISDN__c msisdn = TestHelper.createMSISDN(ban);

		Request__c rq = TestHelper.createRequest(null, null, ban, account);
		rq.Status__c = 'Pending_customer_complete_form';
		insert rq;

		Request__c request = [select Generated_Token__c from Request__c where Id = :rq.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);


		DisconnectionRequestController controller = new DisconnectionRequestController();
		controller.msisdn_3 = 'testMSISDNName';
		controller.request.Request_For__c = 'Disconnection';
		controller.request.Reason_for_disconnection__c = 'Disconnection';
		controller.disconnectReasons.get(0).isSelected = true;
		controller.disconnectReasons.get(0).value = 'testVAl';
		controller.submitDisconnectionRequest();
	}
	
}