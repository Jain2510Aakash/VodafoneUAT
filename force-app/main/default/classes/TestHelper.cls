@isTest
public class TestHelper {

    
	public static List<System_Settings__c> createAndInsertSystemSettings(Map<String, String> settings){
		List<System_Settings__c> systemSettings = createSystemSettings(settings);
		insert systemSettings;
		return systemSettings;
	}

	public static List<System_Settings__c> createSystemSettings(Map<String, String> settings){
		List<System_Settings__c> systemSettings = new List<System_Settings__c>();
		for(String key:settings.keySet()){
			System_Settings__c ss = new System_Settings__c();
			ss.Name = key;
			ss.Value__c = settings.get(key);
			systemSettings.add(ss);
		}
		return systemSettings;
	}

	public static Request__c createAndInsertRequest(Id recordTypeId, Customer_Contract__c contract, BAN__c ban, Account account){
		Request__c request = createRequest(recordTypeId, contract, ban, account);
		insert request;
		return request;
	}

    public static Contact createContact(Id recordTypeId,Account account)
    {
		Contact  obj=new Contact();
        obj.FirstName='Test';
        obj.LastName='Contact';
        obj.Email='rakesh.kumar123@girikon.com';
        if(account!=null)
        {
            obj.AccountId=account.Id;
        }
        obj.RecordTypeId=recordTypeId;
        insert obj;
        return obj;
    }
	public static Request__c createRequest(Id recordTypeId, Customer_Contract__c contract, BAN__c ban, Account account)
    {
        String accRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Authorized_Signatory').getRecordTypeId();
        contact conObj=createContact(accRecordTypeId,account);
		Request__c request = new Request__c();
		if(String.isNotBlank(recordTypeId)){
			request.RecordTypeId = recordTypeId;
		}
		if(contract!=null){
			request.Customer_Contract__c = contract.Id;
		}
		if(ban!=null){
			request.BAN__c = ban.Id;
		}
		if(account!=null){
			request.Account__c = account.Id;
		}
		request.Status__c = 'Not started';
        request.New_BAN__c=true;
        request.Existing_MSISDN__c='12333';
        request.Assigned_To__c='Customer';
        request.Authorized_Signatory_1__c=conObj.Id;
		return request;
	}

	public static Usage__c createAndInsertUsage(MSISDN__c msissdn){
		Usage__c usage = createUsage(msissdn);
		insert usage;
		return usage;
	}

	public static Usage__c createUsage(MSISDN__c msissdn){
		Usage__c usage = new Usage__c();
		if(msissdn!=null){
			usage.MSISDN__c = msissdn.Id;
		}
		usage.Value__c = 42;
		return usage;
	}






	
	public static Account createAccount()
    {
        List<User> user = [Select Id,UserRoleId,UserRole.name from User Where firstname ='ABC'];       
        String accRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
		Account account = new Account();
		account.Name = 'Test Account';
        account.Industry = 'Tourism & Trade'; 
		account.Team_Lead__c=user[0].Id;
        account.RecordTypeId=accRecordTypeId;
		account.Authorized_Signatory_Name1__c = 'Test Name 1';
		account.Authorized_Signatory_Mobile1__c = '111222333';
		account.Authorized_Signatory_Email1__c = 'test@test.test';
		insert account;
		return account;
	}

	public static BAN__c createBAN(Account account){
        String accRecordTypeId = Schema.SObjectType.Ban__c.getRecordTypeInfosByDeveloperName().get('Mobile').getRecordTypeId();
		BAN__c ban = new BAN__c();
		ban.Name = 'testBanNumber';
        ban.RecordTypeId=accRecordTypeId;
		if(account!=null){
			ban.Customer__c = account.Id;
		}
		insert ban;
		return ban;
	}
	public static BAN__c createBANWithRecordType(Account account,String recordTypeId)
    { 
		BAN__c ban = new BAN__c();
		ban.Name = 'testBanNumber';
        ban.RecordTypeId=recordTypeId;
		if(account!=null){
			ban.Customer__c = account.Id;
		}
		insert ban;
		return ban;
	}
	public static MSISDN__c createMSISDN(BAN__c ban){
		MSISDN__c msissdn = new MSISDN__c();
		msissdn.Name = 'testMSISDNName';
		if(ban!=null){
			msissdn.BAN__c = ban.Id;
		}
		insert msissdn;
		return msissdn;
	}

		public static MSISDN__c createMSISDNRK(String Id){
		MSISDN__c msissdn = new MSISDN__c();
		msissdn.Name = 'testMSISDNName';
		msissdn.BAN__c = Id;
		insert msissdn;
		return msissdn;
	}

	public static Request_Detail__c createRequestDetail(Id recordTypeId, Request__c request)
    {
        MSISDN__c msdnObj=createMSISDNRK(request.BAN__c);
		Request_Detail__c requestDetail = new Request_Detail__c();
		if(String.isNotBlank(recordTypeId)){
			requestDetail.RecordTypeId = recordTypeId;
		}
		if(requestDetail!=null){
			requestDetail.Request__c = request.Id;
		}
        requestDetail.MSISDN_Lookup__c=msdnObj.Id;
		insert requestDetail;
		return requestDetail;
	}
    public static Request_Detail__c instanceRequestDetail(Id recordTypeId, Request__c request)
    {
        MSISDN__c msdnObj=createMSISDNRK(request.BAN__c);
		Request_Detail__c requestDetail = new Request_Detail__c();
		if(String.isNotBlank(recordTypeId)){
			requestDetail.RecordTypeId = recordTypeId;
		}
			requestDetail.Request__c = request.Id;
        //requestDetail.MSISDN_Lookup__c=msdnObj.Id;
		//insert requestDetail;
		return requestDetail;
	}

	public static Customer_Contract__c createContract(Account account){
		Customer_Contract__c contract = new Customer_Contract__c();
		if(account!=null){
			contract.Customer__c = account.Id;
		}
        contract.Status__c='Active';
        contract.Subsidy_Amount__c=10;
		insert contract;
		return contract;
	}

	public static Credit__c createCredit(BAN__c ban){
		Credit__c credit = new Credit__c();
		credit.Date__c = Date.newInstance(2017, 1, 1);
		if(ban!=null){
			credit.BAN__c = ban.Id;
		}
		insert credit;
		return credit;
	}
	
}