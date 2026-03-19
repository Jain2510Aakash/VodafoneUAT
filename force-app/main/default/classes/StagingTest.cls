@isTest
private class StagingTest {
	
	@testSetup 
	public static void dataSetup(){
		Account acc = TestHelper.createAccount();
	}
	
	@isTest static void test_InsertBillingStaging1() {
		Account acc = [select Id from Account limit 1];

		Staging__c staging = new Staging__c();
		staging.Account_Id__c = acc.Id;
		staging.BAN_Description__c = 'Test Descr';
		staging.BAN_Number__c = 'testBAN';
		staging.Date__c = Date.newInstance(2017, 1, 1);
		staging.MSISDN__c = 'testMSISDN';
		staging.Plan_Type__c = 'testPlanType';
		staging.Plan__c = 'testPlan';
		staging.Billing_Type__c = 'testType';
		staging.User_Name__c = 'testUserName';
		staging.Service_Type__c = 'testServiceType';
		staging.Value__c = 42;
		insert staging;

		BAN__c ban = [select Name, Description__c, Customer__c from BAN__c limit 1];
		MSISDN__c msisdn = [select Name, BAN__c from MSISDN__c limit 1];
		Billing__c billing = [select Date__c, Type__c, User_Name__c, Plan__c, Plan_Type__c, Value__c, Service_Type__c, MSISDN__c from Billing__c limit 1];

		System.assertEquals(acc.Id, ban.Customer__c);
		System.assertEquals('testBAN', ban.Name);
		System.assertEquals('Test Descr', ban.Description__c);
		System.assertEquals(ban.Id, msisdn.BAN__c);
		System.assertEquals('testMSISDN', msisdn.Name);
		System.assertEquals(msisdn.Id, billing.MSISDN__c);
		System.assertEquals(Date.newInstance(2017, 1, 1), billing.Date__c);
		System.assertEquals('testPlanType', billing.Plan_Type__c);
		System.assertEquals('testPlan', billing.Plan__c);
		System.assertEquals('testType', billing.Type__c);
		System.assertEquals('testUserName', billing.User_Name__c);
		System.assertEquals(42, billing.Value__c);
		System.assertEquals('testServiceType', billing.Service_Type__c);

		List<Staging__c> stagingRemain = [select Id from Staging__c];
		System.assert(stagingRemain.isEmpty());
	}
	
	@isTest static void test_InsertBillingStaging2() {
		Account acc = [select Id from Account limit 1];
		delete acc;

		Staging__c staging = new Staging__c();
		staging.Account_Id__c = acc.Id;
		staging.BAN_Description__c = 'Test Descr';
		staging.BAN_Number__c = 'testBAN';
		staging.Date__c = Date.newInstance(2017, 1, 1);
		staging.MSISDN__c = 'testMSISDN';
		staging.Plan_Type__c = 'testPlanType';
		staging.Plan__c = 'testPlan';
		staging.Billing_Type__c = 'testType';
		staging.User_Name__c = 'testUserName';
		staging.Value__c = 42;
		
		try{
			insert staging;
			System.assert(false); //expecting exception
		}catch(Exception e){
			System.assert(true);
		}

		List<Staging__c> stagingRemain = [select Id from Staging__c];
		System.assert(stagingRemain.isEmpty());
	}


	
	@isTest static void test_InsertUsageStaging1() {
		Account acc = [select Id from Account limit 1];

		Staging__c staging = new Staging__c();
		staging.Account_Id__c = acc.Id;
		staging.BAN_Description__c = 'Test Descr';
		staging.BAN_Number__c = 'testBAN';
		staging.Date__c = Date.newInstance(2017, 1, 1);
		staging.MSISDN__c = 'testMSISDN';
		staging.Usage_Re_Type__c = 'testType';
		staging.Value__c = 42;
		staging.Plan_Type__c = 'testPlanType';
		insert staging;

		Usage__c usage = [select Date__c, Re_Type__c, Value__c, Plan_Type__c, MSISDN__r.Name, MSISDN__r.BAN__r.Name from Usage__c limit 1];

		System.assertEquals('testBAN',usage.MSISDN__r.BAN__r.Name);
		System.assertEquals('testMSISDN', usage.MSISDN__r.Name);
		System.assertEquals(Date.newInstance(2017, 1, 1), usage.Date__c);
		System.assertEquals('testType', usage.Re_Type__c);
		System.assertEquals(42, usage.Value__c);
		System.assertEquals('testPlanType', usage.Plan_Type__c);

		List<Staging__c> stagingRemain = [select Id from Staging__c];
		System.assert(stagingRemain.isEmpty());
	}
	
}