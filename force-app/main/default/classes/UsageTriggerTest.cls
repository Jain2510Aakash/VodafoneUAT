@isTest
private class UsageTriggerTest {
	
	@isTest static void testCalculateMonths_1() {
		Account account = TestHelper.createAccount();
		BAN__c ban = TestHelper.createBAN(account);
		MSISDN__c msisdn = TestHelper.createMSISDN(ban);

		Usage__c usage_1 = TestHelper.createUsage(msisdn);
		usage_1.Date__c = Date.newInstance(2017, 01, 01);
		usage_1.RE_Type__c = 'V2O';
		insert usage_1;

		Usage__c usage_2 = TestHelper.createUsage(msisdn);
		usage_2.Date__c = Date.newInstance(2017, 01, 01);
		usage_2.RE_Type__c = 'NA';
		insert usage_2;

		Usage__c usage_3 = TestHelper.createUsage(msisdn);
		usage_3.Date__c = Date.newInstance(2017, 01, 01);
		usage_3.RE_Type__c = 'V2V';
		insert usage_3;

		Usage__c usage_4 = TestHelper.createUsage(msisdn);
		usage_4.Date__c = Date.newInstance(2017, 01, 01);
		usage_4.RE_Type__c = 'TXT';
		insert usage_4;

		Usage__c usage_5 = TestHelper.createUsage(msisdn);
		usage_5.Date__c = Date.newInstance(2017, 01, 01);
		usage_5.RE_Type__c = 'DATA_USAGE';
		insert usage_5;

		MSISDN__c msisdn_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from MSISDN__c where Id=:msisdn.Id];
		BAN__c ban_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from BAN__c where Id=:ban.Id];
		Account account_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from Account where Id=:account.Id];

		System.assertEquals(1, msisdn_test.Month_Count_Voice__c);
		System.assertEquals(1, msisdn_test.Month_Count_Data__c);
		System.assertEquals(1, msisdn_test.Month_Count_Text__c);

		System.assertEquals(1, ban_test.Month_Count_Voice__c);
		System.assertEquals(1, ban_test.Month_Count_Data__c);
		System.assertEquals(1, ban_test.Month_Count_Text__c);

		System.assertEquals(1, account_test.Month_Count_Voice__c);
		System.assertEquals(1, account_test.Month_Count_Data__c);
		System.assertEquals(1, account_test.Month_Count_Text__c);

		delete usage_1;
		delete usage_4;
		delete usage_5;

		msisdn_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from MSISDN__c where Id=:msisdn.Id];
		ban_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from BAN__c where Id=:ban.Id];
		account_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from Account where Id=:account.Id];

		System.assertEquals(1, msisdn_test.Month_Count_Voice__c);
		System.assertEquals(0, msisdn_test.Month_Count_Data__c);
		System.assertEquals(0, msisdn_test.Month_Count_Text__c);

		System.assertEquals(1, ban_test.Month_Count_Voice__c);
		System.assertEquals(0, ban_test.Month_Count_Data__c);
		System.assertEquals(0, ban_test.Month_Count_Text__c);

		System.assertEquals(1, account_test.Month_Count_Voice__c);
		System.assertEquals(0, account_test.Month_Count_Data__c);
		System.assertEquals(0, account_test.Month_Count_Text__c);
	}
	
	@isTest static void testCalculateMonths_2() {
		Account account = TestHelper.createAccount();
		BAN__c ban = TestHelper.createBAN(account);
		MSISDN__c msisdn = TestHelper.createMSISDN(ban);
		MSISDN__c msisdn2 = TestHelper.createMSISDN(ban);

		Usage__c usage_1 = TestHelper.createUsage(msisdn);
		usage_1.Date__c = Date.newInstance(2017, 01, 01);
		usage_1.RE_Type__c = 'V2O';
		insert usage_1;

		Usage__c usage_2 = TestHelper.createUsage(msisdn2);
		usage_2.Date__c = Date.newInstance(2017, 02, 01);
		usage_2.RE_Type__c = 'NA';
		insert usage_2;

		Usage__c usage_3 = TestHelper.createUsage(msisdn);
		usage_3.Date__c = Date.newInstance(2017, 01, 01);
		usage_3.RE_Type__c = 'V2V';
		insert usage_3;

		Usage__c usage_4 = TestHelper.createUsage(msisdn);
		usage_4.Date__c = Date.newInstance(2017, 01, 01);
		usage_4.RE_Type__c = 'TXT';
		insert usage_4;

		Usage__c usage_5 = TestHelper.createUsage(msisdn);
		usage_5.Date__c = Date.newInstance(2017, 01, 01);
		usage_5.RE_Type__c = 'DATA_USAGE';
		insert usage_5;

		MSISDN__c msisdn_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from MSISDN__c where Id=:msisdn.Id];
		BAN__c ban_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from BAN__c where Id=:ban.Id];
		Account account_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from Account where Id=:account.Id];

		System.assertEquals(1, msisdn_test.Month_Count_Voice__c);
		System.assertEquals(1, msisdn_test.Month_Count_Data__c);
		System.assertEquals(1, msisdn_test.Month_Count_Text__c);

		System.assertEquals(2, ban_test.Month_Count_Voice__c);
		System.assertEquals(1, ban_test.Month_Count_Data__c);
		System.assertEquals(1, ban_test.Month_Count_Text__c);

		System.assertEquals(2, account_test.Month_Count_Voice__c);
		System.assertEquals(1, account_test.Month_Count_Data__c);
		System.assertEquals(1, account_test.Month_Count_Text__c);

		delete usage_1;
		delete usage_4;
		delete usage_5;

		msisdn_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from MSISDN__c where Id=:msisdn.Id];
		ban_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from BAN__c where Id=:ban.Id];
		account_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from Account where Id=:account.Id];

		System.assertEquals(1, msisdn_test.Month_Count_Voice__c);
		System.assertEquals(0, msisdn_test.Month_Count_Data__c);
		System.assertEquals(0, msisdn_test.Month_Count_Text__c);

		System.assertEquals(2, ban_test.Month_Count_Voice__c);
		System.assertEquals(0, ban_test.Month_Count_Data__c);
		System.assertEquals(0, ban_test.Month_Count_Text__c);

		System.assertEquals(2, account_test.Month_Count_Voice__c);
		System.assertEquals(0, account_test.Month_Count_Data__c);
		System.assertEquals(0, account_test.Month_Count_Text__c);
	}
	
	@isTest static void testCalculateMonths_3() {
		Account account = TestHelper.createAccount();
		BAN__c ban = TestHelper.createBAN(account);
		MSISDN__c msisdn = TestHelper.createMSISDN(ban);
		MSISDN__c msisdn2 = TestHelper.createMSISDN(ban);

		Usage__c usage_1 = TestHelper.createUsage(msisdn);
		usage_1.Date__c = Date.newInstance(2017, 01, 01);
		usage_1.RE_Type__c = 'V2O';
		insert usage_1;

		Usage__c usage_2 = TestHelper.createUsage(msisdn2);
		usage_2.Date__c = Date.newInstance(2017, 02, 01);
		usage_2.RE_Type__c = 'NA';
		insert usage_2;

		Usage__c usage_3 = TestHelper.createUsage(msisdn);
		usage_3.Date__c = Date.newInstance(2017, 01, 01);
		usage_3.RE_Type__c = 'V2V';
		insert usage_3;

		Usage__c usage_4 = TestHelper.createUsage(msisdn);
		usage_4.Date__c = Date.newInstance(2017, 01, 01);
		usage_4.RE_Type__c = 'TXT';
		insert usage_4;

		Usage__c usage_5 = TestHelper.createUsage(msisdn);
		usage_5.Date__c = Date.newInstance(2017, 01, 01);
		usage_5.RE_Type__c = 'DATA_USAGE';
		insert usage_5;

		MSISDN__c msisdn_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from MSISDN__c where Id=:msisdn.Id];
		BAN__c ban_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from BAN__c where Id=:ban.Id];
		Account account_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from Account where Id=:account.Id];

		System.assertEquals(1, msisdn_test.Month_Count_Voice__c);
		System.assertEquals(1, msisdn_test.Month_Count_Data__c);
		System.assertEquals(1, msisdn_test.Month_Count_Text__c);

		System.assertEquals(2, ban_test.Month_Count_Voice__c);
		System.assertEquals(1, ban_test.Month_Count_Data__c);
		System.assertEquals(1, ban_test.Month_Count_Text__c);

		System.assertEquals(2, account_test.Month_Count_Voice__c);
		System.assertEquals(1, account_test.Month_Count_Data__c);
		System.assertEquals(1, account_test.Month_Count_Text__c);

		delete usage_1;
		delete usage_3;

		msisdn_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from MSISDN__c where Id=:msisdn.Id];
		ban_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from BAN__c where Id=:ban.Id];
		account_test = [select Month_Count_Voice__c, Month_Count_Text__c, Month_Count_Data__c from Account where Id=:account.Id];

		System.assertEquals(0, msisdn_test.Month_Count_Voice__c);
		System.assertEquals(1, msisdn_test.Month_Count_Data__c);
		System.assertEquals(1, msisdn_test.Month_Count_Text__c);

		System.assertEquals(1, ban_test.Month_Count_Voice__c);
		System.assertEquals(1, ban_test.Month_Count_Data__c);
		System.assertEquals(1, ban_test.Month_Count_Text__c);

		System.assertEquals(1, account_test.Month_Count_Voice__c);
		System.assertEquals(1, account_test.Month_Count_Data__c);
		System.assertEquals(1, account_test.Month_Count_Text__c);
	}
	
}