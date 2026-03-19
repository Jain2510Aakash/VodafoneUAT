public with sharing class StagingTriggerClass {
	private static String generateMSISDNExtId(Staging__c staging){
		return staging.BAN_Number__c + staging.MSISDN__c;
	}
	
	public static void upsertBANs(List<Staging__c> stagingList){
		if(stagingList!=null && !stagingList.isEmpty()){
            System.debug('Processing Bans');
			
			Map<String, BAN__c> bans = new Map<String, BAN__c>();
			for(Staging__c staging:stagingList){
				BAN__c ban = new BAN__c();
				ban.BAN_Number_ext_id__c = staging.BAN_Number__c;
				ban.Customer__c = staging.Account_Id__c;
				ban.Description__c = staging.BAN_Description__c;

				bans.put(ban.BAN_Number_ext_id__c, ban);
			}

			if(!bans.isEmpty()){
                System.debug('Upserting Bans '+bans.size());
				upsert bans.values() BAN_Number_ext_id__c;
			}
		}
	}
	
	public static void upsertMSISDNs(List<Staging__c> stagingList){
		if(stagingList!=null && !stagingList.isEmpty()){
            System.debug('Processing MSISDNs ');
			Map<String, MSISDN__c> msisdns = new Map<String, MSISDN__c>();
			for(Staging__c staging:stagingList){
				MSISDN__c msisdn = new MSISDN__c();
				msisdn.Name = staging.MSISDN__c;
				msisdn.MSISDN_ext_id__c = generateMSISDNExtId(staging);
				msisdn.User_Name__c = staging.User_Name__c;
				msisdn.Product_Plan__c = staging.Plan__c;

				BAN__c ban = new BAN__c(BAN_Number_ext_id__c=staging.BAN_Number__c);
				msisdn.BAN__r = ban;

				msisdns.put(msisdn.MSISDN_ext_id__c, msisdn);
			}

			if(!msisdns.isEmpty()){
                System.debug('Upserting MSISDNs '+msisdns.size());
				upsert msisdns.values() MSISDN_ext_id__c;
			}
		}
	}

	public static void insertBilling(List<Staging__c> stagingList){
		if(stagingList!=null && !stagingList.isEmpty()){
            System.debug('Processing Billing ');
			List<Billing__c> billingList = new List<Billing__c>();
			for(Staging__c staging:stagingList){
				if(String.isNotBlank(staging.Billing_Type__c)){
					Billing__c billing = new Billing__c();
					billing.Date__c = staging.Date__c;
					billing.Type__c = staging.Billing_Type__c;
					billing.User_Name__c = staging.User_Name__c;
					billing.Plan__c = staging.Plan__c;
					billing.Plan_Type__c = staging.Plan_Type__c;
					billing.Value__c = staging.Value__c;
					billing.Service_Type__c = staging.Service_Type__c;

					MSISDN__c msisdn = new MSISDN__c(MSISDN_ext_id__c=generateMSISDNExtId(staging));
					billing.MSISDN__r = msisdn;

					billingList.add(billing);
				}
			}

			if(!billingList.isEmpty()){
                System.debug('Inserting Billing lines '+billingList.size());
				insert billingList;
			}
		}
	}

	public static void insertUsage(List<Staging__c> stagingList){
		if(stagingList!=null && !stagingList.isEmpty()){
            System.debug('Processing Usage ');
			List<Usage__c> usageList = new List<Usage__c>();
			for(Staging__c staging:stagingList){
				if(String.isNotBlank(staging.Usage_Re_Type__c)){
					Usage__c usage = new Usage__c();
					usage.Date__c = staging.Date__c;
					usage.RE_Type__c = staging.Usage_Re_Type__c;
					usage.Value__c = staging.Value__c;
					usage.Plan_Type__c = staging.Plan_Type__c;

					MSISDN__c msisdn = new MSISDN__c(MSISDN_ext_id__c=generateMSISDNExtId(staging));
					usage.MSISDN__r = msisdn;

					usageList.add(usage);
				}
			}

			if(!usageList.isEmpty()){
                System.debug('Inserting Usage lines '+usageList.size());
				insert usageList;
			}
		}
	}

	public static void deleteStagingRecords(List<Staging__c> stagingList){
		if(stagingList!=null && !stagingList.isEmpty()){
			Set<Id> stagingIds = new Set<Id>();
			for(Staging__c staging:stagingList){
				stagingIds.add(staging.Id);
			}

			List<Staging__c> stagingToDelete = [select Id from Staging__c where id in :stagingIds];

			delete stagingToDelete;
		}
	}
}