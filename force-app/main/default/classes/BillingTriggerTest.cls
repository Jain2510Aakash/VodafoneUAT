@isTest
private class BillingTriggerTest {

	@testSetup 
	public static void dataSetup(){
		Account acc = TestHelper.createAccount();
		BAN__c ban = TestHelper.createBAN(acc);
		MSISDN__c msissdn = TestHelper.createMSISDN(ban);

		List<Billing__c> billingList = new List<Billing__c>();
		billingList.add(new Billing__c(Date__c=Date.newInstance(2017, 1, 1), MSISDN__c=msissdn.Id, Value__c=42));
		billingList.add(new Billing__c(Date__c=Date.newInstance(2017, 1, 1), MSISDN__c=msissdn.Id, Value__c=43));
		billingList.add(new Billing__c(Date__c=Date.newInstance(2017, 1, 1), MSISDN__c=msissdn.Id, Value__c=44));
		billingList.add(new Billing__c(Date__c=Date.newInstance(2017, 1, 1), MSISDN__c=msissdn.Id, Value__c=45));
		billingList.add(new Billing__c(Date__c=Date.newInstance(2017, 1, 1), MSISDN__c=msissdn.Id, Value__c=46));
		insert billingList;
	}
	
	@isTest static void testBanId() {
		List<Billing__c> billingList = [select BAN__c from Billing__c];
		System.debug('billingList = '+billingList);
		BAN__c ban = [select Id from BAN__c];
		
		System.assertEquals(5, billingList.size());
		System.assertEquals(ban.Id, billingList.get(0).BAN__c);
		System.assertEquals(ban.Id, billingList.get(1).BAN__c);
		System.assertEquals(ban.Id, billingList.get(2).BAN__c);
		System.assertEquals(ban.Id, billingList.get(3).BAN__c);
		System.assertEquals(ban.Id, billingList.get(4).BAN__c);
	}
	
	@isTest static void testAgregateAfterInsert() {
		BAN__c ban = [select Id from BAN__c];
		Aggregated_History__c aggregate = [select Billing__c, BAN__c, Billing_List__c from Aggregated_History__c];
		
		System.debug('Billing_List__c = '+aggregate.Billing_List__c);
		System.assertEquals(ban.Id, aggregate.BAN__c);
		System.assertEquals(220, aggregate.Billing__c);
	}
	
	@isTest static void testAgregateAfterDeleteUndelete() {
		BAN__c ban = [select Id from BAN__c];
		
		Billing__c billing = [select Id from Billing__c where Value__c=42];
		delete billing;

		Aggregated_History__c aggregate1 = [select Billing__c, BAN__c, Billing_List__c from Aggregated_History__c];
		System.assertEquals(178, aggregate1.Billing__c);

		undelete billing;

		Aggregated_History__c aggregate2 = [select Billing__c, BAN__c, Billing_List__c from Aggregated_History__c];
		System.assertEquals(220, aggregate2.Billing__c);
	}
	
}