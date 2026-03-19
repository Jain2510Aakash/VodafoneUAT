public class UsageTriggerClass {

	public static void countMonths(List<Usage__c> usages){
		Set<Id> usageIds = new Set<Id>();
		Set<Id> msisdnIds = new Set<Id>();
		for(Usage__c usage:usages){
			usageIds.add(usage.Id);
			msisdnIds.add(usage.MSISDN__c);
		}

		Map<Id, MSISDN__c> msisdnMap = new Map<Id, MSISDN__c>([
			select 
				Month_Count_Voice__c, 
				Month_Count_Text__c, 
				Month_Count_Data__c,
				Usage_Months__c,
				BAN__c, 
				BAN__r.Customer__c
			from MSISDN__c 
			where Id in :msisdnIds
		]);

		if(Trigger.isDelete){
			List<Usage__c> remainingUsages = [
				select 
					MSISDN__c, 
					Date__c, 
					RE_Type__c 
				from Usage__c 
				where 
					MSISDN__c in :msisdnMap.keySet() and
					Id not in :usageIds
			];
			for(Usage__c usage:usages){
				Integer month = usage.Date__c.month();
				MSISDN__c msisdn = msisdnMap.get(usage.MSISDN__c);
				removeMonth(msisdn, remainingUsages, month, usage.RE_Type__c);
			}
		}else if(Trigger.isInsert){
			for(Usage__c usage:usages){
				Integer month = usage.Date__c.month();
				MSISDN__c msisdn = msisdnMap.get(usage.MSISDN__c);
				addMonth(msisdn, month, usage.RE_Type__c);
			}
		}
		update msisdnMap.values();

		
		Set<Id> banIds = new Set<Id>();
		Set<Id> accountIds = new Set<Id>();
		for(MSISDN__c msisdn:msisdnMap.values()){
			banIds.add(msisdn.BAN__c);
			accountIds.add(msisdn.BAN__r.Customer__c);
		}


		//calculate months bo BANs 
		Map<Id, BAN__c> banMap = new Map<Id, BAN__c>([
			select 
				Month_Count_Voice__c, 
				Month_Count_Text__c, 
				Month_Count_Data__c,
				Usage_Months__c
			from BAN__c 
			where Id in :banIds
		]);

		for(BAN__c ban:banMap.values()){
			ban.Usage_Months__c = JSON.serialize(new UsageTriggerClass.MonthCounter());
		}

		List<MSISDN__c> allMsisdns = [select BAN__c, Usage_Months__c from MSISDN__c where BAN__c in :banMap.keySet()];

		for(MSISDN__c msisdn:allMsisdns){
			BAN__c ban = banMap.get(msisdn.BAN__c);
			UsageTriggerClass.MonthCounter banMonthCounter = (UsageTriggerClass.MonthCounter)JSON.deserialize(ban.Usage_Months__c, UsageTriggerClass.MonthCounter.class);

			if(String.isNotBlank(msisdn.Usage_Months__c)){
				UsageTriggerClass.MonthCounter msisdnMonthCounter = (UsageTriggerClass.MonthCounter)JSON.deserialize(msisdn.Usage_Months__c, UsageTriggerClass.MonthCounter.class);
				banMonthCounter.voiceMonths.addAll(msisdnMonthCounter.voiceMonths);
				banMonthCounter.textMonths.addAll(msisdnMonthCounter.textMonths);
				banMonthCounter.dataMonths.addAll(msisdnMonthCounter.dataMonths);
			}

			ban.Usage_Months__c = JSON.serialize(banMonthCounter);
			ban.Month_Count_Voice__c = banMonthCounter.voiceMonths.size();
			ban.Month_Count_Text__c = banMonthCounter.textMonths.size();
			ban.Month_Count_Data__c = banMonthCounter.dataMonths.size();
		}

		update banMap.values();


		//calculate months bo BANs 
		Map<Id, Account> accountMap = new Map<Id, Account>([
			select 
				Month_Count_Voice__c, 
				Month_Count_Text__c, 
				Month_Count_Data__c,
				Usage_Months__c
			from Account 
			where Id in :accountIds
		]);

		for(Account account:accountMap.values()){
			account.Usage_Months__c = JSON.serialize(new UsageTriggerClass.MonthCounter());
		}

		List<BAN__c> allBans = [
			select Customer__c, Usage_Months__c from BAN__c where Customer__c in :accountMap.keySet()
		];

		for(BAN__c ban:allBans){
			Account account = accountMap.get(ban.Customer__c);
			UsageTriggerClass.MonthCounter accountMonthCounter = (UsageTriggerClass.MonthCounter)JSON.deserialize(account.Usage_Months__c, UsageTriggerClass.MonthCounter.class);
			
			if(String.isNotBlank(ban.Usage_Months__c)){
				MonthCounter banMonthCounter = (UsageTriggerClass.MonthCounter)JSON.deserialize(ban.Usage_Months__c, UsageTriggerClass.MonthCounter.class);
				accountMonthCounter.voiceMonths.addAll(banMonthCounter.voiceMonths);
				accountMonthCounter.textMonths.addAll(banMonthCounter.textMonths);
				accountMonthCounter.dataMonths.addAll(banMonthCounter.dataMonths);
			}

			account.Usage_Months__c = JSON.serialize(accountMonthCounter);
			account.Month_Count_Voice__c = accountMonthCounter.voiceMonths.size();
			account.Month_Count_Text__c = accountMonthCounter.textMonths.size();
			account.Month_Count_Data__c = accountMonthCounter.dataMonths.size();
		}
		update accountMap.values();
	}

	private static void addMonth(MSISDN__c msisdn, Integer month, String usageType){
		String monthCounterJson = String.valueOf(msisdn.Usage_Months__c);
		MonthCounter monthCounter;
		if(String.isBlank(monthCounterJson)){
			monthCounter = new MonthCounter();
		}else{
			monthCounter = (UsageTriggerClass.MonthCounter)JSON.deserialize(monthCounterJson, UsageTriggerClass.MonthCounter.class);
		}

		if('V2O'.equals(usageType) || 'V2V'.equals(usageType) || 'NA'.equals(usageType)){
			monthCounter.voiceMonths.add(month);
			msisdn.Month_Count_Voice__c = monthCounter.voiceMonths.size();
		}else if('TXT'.equals(usageType)){
			monthCounter.textMonths.add(month);
			msisdn.Month_Count_Text__c = monthCounter.textMonths.size();
		}else if('DATA_USAGE'.equals(usageType)){
			monthCounter.dataMonths.add(month);
			msisdn.Month_Count_Data__c = monthCounter.dataMonths.size();
		}

		msisdn.Usage_Months__c = JSON.serialize(monthCounter);
	}

	private static void removeMonth(MSISDN__c msisdn, List<Usage__c> remainingUsages, Integer month, String usageType){
		System.debug('removing usage type='+usageType+', month='+month);
		for(Usage__c existingUsage:remainingUsages){
			if(existingUsage.MSISDN__c.equals(msisdn.Id)){
				System.debug('existingUsage = '+existingUsage);
				Integer existingUsageMonth = existingUsage.Date__c.month();
				if(existingUsageMonth==month){
					if('V2O'.equals(usageType) || 'V2V'.equals(usageType) || 'NA'.equals(usageType)){
						if('V2O'.equals(existingUsage.RE_Type__c) || 'V2V'.equals(existingUsage.RE_Type__c) || 'NA'.equals(existingUsage.RE_Type__c)){
							// there is exiting usage of the voice type and month
							//do not remove month from Msisdn
							return;
						}
					}else if('TXT'.equals(usageType) && 'TXT'.equals(existingUsage.RE_Type__c)){
						// there is exiting usage of the text type and month
						//do not remove month from Msisdn
						return;
					}else if('DATA_USAGE'.equals(usageType) && 'DATA_USAGE'.equals(existingUsage.RE_Type__c)){
						// there is exiting usage of the data type and month
						//do not remove month from Msisdn
						return;
					}
				}
			}
		}

		String monthCounterJson = String.valueOf(msisdn.Usage_Months__c);
		MonthCounter monthCounter;
		if(String.isBlank(monthCounterJson)){
			monthCounter = new MonthCounter();
		}else{
			monthCounter = (UsageTriggerClass.MonthCounter)JSON.deserialize(monthCounterJson, UsageTriggerClass.MonthCounter.class);
		}

		if('V2O'.equals(usageType) || 'V2V'.equals(usageType) || 'NA'.equals(usageType)){
			if(monthCounter.voiceMonths.contains(month)){
				monthCounter.voiceMonths.remove(month);
				msisdn.Month_Count_Voice__c = monthCounter.voiceMonths.size();
			}
		}else if('TXT'.equals(usageType)){
			if(monthCounter.textMonths.contains(month)){
				monthCounter.textMonths.remove(month);
				msisdn.Month_Count_Text__c = monthCounter.textMonths.size();
			}
		}else if('DATA_USAGE'.equals(usageType)){
			if(monthCounter.dataMonths.contains(month)){
				monthCounter.dataMonths.remove(month);
				msisdn.Month_Count_Data__c = monthCounter.dataMonths.size();
			}
		}

		msisdn.Usage_Months__c = JSON.serialize(monthCounter);

		System.debug('msisdn = '+msisdn);
		System.debug('msisdn.Usage_Months__c = '+msisdn.Usage_Months__c);
	}

	public class MonthCounter{
		public Set<Integer> voiceMonths;
		public Set<Integer> textMonths;
		public Set<Integer> dataMonths;

		public MonthCounter(){
			this.voiceMonths = new Set<Integer>();
			this.textMonths = new Set<Integer>();
			this.dataMonths = new Set<Integer>();
		}
	}
}