/*
* Created By: RK	
* Date : 26-12-2023
* Class Name : CustomerApprovalController,AcceptancePdfController.
* Last ModifiedDate : 26-12-2023
*/
@isTest
private class CustomerApprovalControllerTest {
	@testSetup
    static void makeData()
    {               
        Profile pf= [Select Id from profile where Name='System Administrator'];
        
        UserRole roleId=[select id,name,developername from userrole where developername='Team_Leaders_Closers'];
        
        String orgId=UserInfo.getOrganizationId(); 
        String dateString=String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','') ;
        Integer RandomId=Integer.valueOf(Math.rint(Math.random()*1000000)); 
        String uniqueName=orgId+dateString+RandomId; 
        User User = new User(firstname = 'ABC', 
                             lastName = 'XYZ', 
                             email = uniqueName + '@test' + orgId + '.org', 
                             Username = uniqueName + '@test' + orgId + '.org', 
                             EmailEncodingKey = 'ISO-8859-1', 
                             Alias = uniqueName.substring(18, 23), 
                             TimeZoneSidKey = 'America/Los_Angeles', 
                             LocaleSidKey = 'en_US', 
                             LanguageLocaleKey = 'en_US', 
                             ProfileId = pf.Id,
                             UserRoleId = roleId.Id
                            ); 
        
        insert user;     
        system.debug('user data= '+user);
    }
	@isTest static void testNoIdError() {
		CustomerApprovalController controller = new CustomerApprovalController();
        AcceptancePdfController accController=new AcceptancePdfController();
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

	@isTest static void testNoTokenError() {
		ApexPages.currentPage().getParameters().put('id', 'testId');
		CustomerApprovalController controller = new CustomerApprovalController();
        AcceptancePdfController accController=new AcceptancePdfController();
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

	@isTest static void testNoRequestError() {
		ApexPages.currentPage().getParameters().put('id', 'testId');
		ApexPages.currentPage().getParameters().put('t', 'testToken');
		CustomerApprovalController controller = new CustomerApprovalController();
		AcceptancePdfController accController=new AcceptancePdfController();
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

	@isTest static void testRequestStatusError() {
        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
        
        Id recordTypeId = Request__c.sObjectType.getDescribe().getRecordTypeInfosByDevelopername().get('Subsidy_Drawdown_Request').getRecordTypeId();
        Request__c r = TestHelper.createRequest(recordTypeId, null, ban, account);
        r.New_BAN__c = true;
        r.New_Contract__c = true;
        r.Existing_MSISDN__c='12333';
		insert r;

		Request__c request = [select Id, Generated_Token__c from Request__c where Id=:r.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);
		CustomerApprovalController controller = new CustomerApprovalController();
        AcceptancePdfController accController=new AcceptancePdfController();

		System.assert(controller.errorState);
		
		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('Request is not pending customer approval')){
				messageExists = true;
			}
		}
		system.assert(messageExists);
	}

	@isTest static void testNoPendingApprovalError() {
        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
        
        Id recordTypeId = Request__c.sObjectType.getDescribe().getRecordTypeInfosByDevelopername().get('Subsidy_Drawdown_Request').getRecordTypeId();
        Request__c r = TestHelper.createRequest(recordTypeId, null, ban, account);
        r.New_BAN__c = true;
        r.New_Contract__c = true;
        r.Existing_MSISDN__c='12333';
		r.Status__c = 'Pending customer approval';
		insert r;

		Request__c request = [select Id, Generated_Token__c from Request__c where Id=:r.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);
		CustomerApprovalController controller = new CustomerApprovalController();
		AcceptancePdfController accController=new AcceptancePdfController();
		System.assert(controller.errorState);
		
		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('There is no pending approval for your request')){
				messageExists = true;
			}
		}
		system.assert(messageExists);
	}

	@isTest static void testStartApproval() {
		System_Settings__c ss1 = new System_Settings__c();
		ss1.Name = 'termsAndConditions.URL';
		ss1.Value__c = 'testUrl1';
		insert ss1;

		System_Settings__c ss2 = new System_Settings__c();
		ss2.Name = 'vodafoneWebsite.URL';
		ss2.Value__c = 'testUrl2';
		insert ss2;

        Id rtId = Schema.SObjectType.Request__c.getRecordTypeInfosByDevelopername().get('New_Connection').getRecordTypeId();
        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
        
        Request__c r = TestHelper.createRequest(rtId, null, ban, account);
        r.New_BAN__c = true;
        r.New_Contract__c = true;
        r.Existing_MSISDN__c='12333';
        r.Deposit_Receipt_No__c = 'test Number';
         r.Status__c = 'Draft';
        insert r;

		Request_Detail__c rd = new Request_Detail__c();
		rd.Request__c = r.Id;
		insert rd;

		Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
		app.setObjectId(r.Id);
		Approval.ProcessResult result = Approval.process(app);

		Request__c request = [select Id, Generated_Token__c from Request__c where Id=:r.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);
		CustomerApprovalController controller = new CustomerApprovalController();
		AcceptancePdfController accController=new AcceptancePdfController();
		System.assertEquals('testUrl1', controller.termsAndConditionsUrl);
		System.assertEquals('testUrl2', controller.vodafoneWebSiteUrl);
	}

	@isTest static void testDoAcceptError() {
		System_Settings__c ss1 = new System_Settings__c();
		ss1.Name = 'termsAndConditions.URL';
		ss1.Value__c = 'testUrl1';
		insert ss1;

		System_Settings__c ss2 = new System_Settings__c();
		ss2.Name = 'vodafoneWebsite.URL';
		ss2.Value__c = 'testUrl2';
		insert ss2;

        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
		Id rtId = Schema.SObjectType.Request__c.getRecordTypeInfosByDeveloperName().get('New_Connection').getRecordTypeId();
		
		Request__c r = TestHelper.createRequest(rtId, null, null, account);
        r.Deposit_Receipt_No__c = 'test Number';
        r.Status__c = 'Draft';
		insert r;

		Request_Detail__c rd = new Request_Detail__c();
		rd.Request__c = r.Id;
		insert rd;

		Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
		app.setObjectId(r.Id);
		Approval.ProcessResult result = Approval.process(app);

		Request__c request = [select Id, Generated_Token__c, Agree_With_Terms_And_Conditions__c from Request__c where Id=:r.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);
		CustomerApprovalController controller = new CustomerApprovalController();
		AcceptancePdfController accController=new AcceptancePdfController();
		controller.doAccept();
		accController.doAccept();
		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('You have not agreed to terms and conditions')){
				messageExists = true;
			}
		}
		//system.assert(messageExists);
	}

	@isTest static void testDoAccept() {
		System_Settings__c ss1 = new System_Settings__c();
		ss1.Name = 'termsAndConditions.URL';
		ss1.Value__c = 'testUrl1';
		insert ss1;

		System_Settings__c ss2 = new System_Settings__c();
		ss2.Name = 'vodafoneWebsite.URL';
		ss2.Value__c = 'testUrl2';
		insert ss2;

        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
		Id rtId = Schema.SObjectType.Request__c.getRecordTypeInfosByDeveloperName().get('New_Connection').getRecordTypeId();
		
		Request__c r = TestHelper.createRequest(rtId, null, null, account);
        r.Deposit_Receipt_No__c = 'test Number';
        r.Status__c = 'Draft';
		insert r;

		Request_Detail__c rd = new Request_Detail__c();
		rd.Request__c = r.Id;
		insert rd;

		Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
		app.setObjectId(r.Id);
		Approval.ProcessResult result = Approval.process(app);

		Request__c request = [select Id, Generated_Token__c from Request__c where Id=:r.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);
		CustomerApprovalController controller = new CustomerApprovalController();
		AcceptancePdfController accController=new AcceptancePdfController();
		controller.request.Agree_With_Terms_And_Conditions__c = true;
		controller.doAccept();
        accController.request.Agree_With_Terms_And_Conditions__c = true;
        accController.doAccept();
	}

	@isTest static void testDoDeclineError() {
		System_Settings__c ss1 = new System_Settings__c();
		ss1.Name = 'termsAndConditions.URL';
		ss1.Value__c = 'testUrl1';
		insert ss1;

		System_Settings__c ss2 = new System_Settings__c();
		ss2.Name = 'vodafoneWebsite.URL';
		ss2.Value__c = 'testUrl2';
		insert ss2;
        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
		Id rtId = Schema.SObjectType.Request__c.getRecordTypeInfosByDeveloperName().get('New_Connection').getRecordTypeId();
		
		Request__c r = TestHelper.createRequest(rtId, null, null, account);
        r.Deposit_Receipt_No__c = 'test Number';
        r.Status__c = 'Draft';
		insert r;

		Request_Detail__c rd = new Request_Detail__c();
		rd.Request__c = r.Id;
		insert rd;

		Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
		app.setObjectId(r.Id);
		Approval.ProcessResult result = Approval.process(app);

		Request__c request = [select Id, Generated_Token__c from Request__c where Id=:r.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);
		CustomerApprovalController controller = new CustomerApprovalController();
		AcceptancePdfController accController=new AcceptancePdfController();
		controller.doDecline();
		accController.doDecline();
		List<Apexpages.Message> msgs = ApexPages.getMessages();
		boolean messageExists = false;
		for(Apexpages.Message msg:msgs){
			if (msg.getDetail().contains('Comment was not entered. Please enter your decline reason into the comment field.')){
				messageExists = true;
			}
		}
		//system.assert(messageExists);
	}

	@isTest static void testDoDecline() {
		System_Settings__c ss1 = new System_Settings__c();
		ss1.Name = 'termsAndConditions.URL';
		ss1.Value__c = 'testUrl1';
		insert ss1;

		System_Settings__c ss2 = new System_Settings__c();
		ss2.Name = 'vodafoneWebsite.URL';
		ss2.Value__c = 'testUrl2';
		insert ss2;

        Account account = TestHelper.createAccount();
        BAN__c ban = TestHelper.createBAN(account);
        MSISDN__c msissdn = TestHelper.createMSISDN(ban);
        Customer_Contract__c contract = TestHelper.createContract(account);
		Id rtId = Schema.SObjectType.Request__c.getRecordTypeInfosByDeveloperName().get('New_Connection').getRecordTypeId();
		
		Request__c r = TestHelper.createRequest(rtId, null, null, account);
        r.Deposit_Receipt_No__c = 'test Number';
        r.Status__c = 'Draft';
		insert r;

		Request_Detail__c rd = new Request_Detail__c();
		rd.Request__c = r.Id;
		insert rd;

		Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
		app.setObjectId(r.Id);
		Approval.ProcessResult result = Approval.process(app);

		Request__c request = [select Id, Generated_Token__c from Request__c where Id=:r.Id];

		ApexPages.currentPage().getParameters().put('id', request.Id);
		ApexPages.currentPage().getParameters().put('t', request.Generated_Token__c);
		CustomerApprovalController controller = new CustomerApprovalController();
        AcceptancePdfController accController=new AcceptancePdfController();

		controller.utilObject.Text_Area_Long_1__c = 'comments';
		controller.doDecline();
        accController.utilObject.Text_Area_Long_1__c = 'comments';
        accController.doDecline();
	}
}