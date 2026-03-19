public with sharing class BillingTriggerClass {
	
	public static void setBanIds(List<Billing__c> billingList){
		Set<Id> msisdnIds = new Set<Id>();
		for(Billing__c billing:billingList){
			msisdnIds.add(billing.MSISDN__c);
		}

		Map<Id, MSISDN__c> msisdns = new Map<Id, MSISDN__c>([select BAN__c from MSISDN__c where Id in :msisdnIds]);

		for(Billing__c billing:billingList){
			billing.BAN__c = msisdns.get(billing.MSISDN__c).BAN__c;
		}
	}

	public static void aggregate(List<Billing__c> billingList){
		Aggregator agg = new Aggregator();
		agg.aggregate(billingList);
	}

	public static void deleteFromAggregate(List<Billing__c> billingList){
		Aggregator agg = new Aggregator();
		agg.deleteFromAggregate(billingList);
	}
}