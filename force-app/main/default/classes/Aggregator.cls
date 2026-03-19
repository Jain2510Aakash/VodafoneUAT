public class Aggregator {

	//aggregates data monthly

	public void aggregate(List<SObject> objects){
		if(objects==null){
			throw new CustomException('Failed to aggregate. List of objects is null');
		}
		if(objects.isEmpty()){
			throw new CustomException('Failed to aggregate. List of objects is empty');
		}
		if(
			!(objects instanceof List<Billing__c>) &&
			!(objects instanceof List<IN_Billing__c>) &&
			!(objects instanceof List<Credit__c>) 
		){
			throw new CustomException('Failed to aggregate. Unsupported object type');
		}

		List<Aggregated_History__c> aggregatedHistoryList = queryAggregatedHistory(objects);

		List<Aggregated_History__c> aggregatedHistoryListInsert = new List<Aggregated_History__c>();
		List<Aggregated_History__c> aggregatedHistoryListUpdate = new List<Aggregated_History__c>();
		
		System.debug('Starting to aggregate');
		System.debug('Existing aggregatedHistoryList = '+aggregatedHistoryList.size());
		
		System.debug('objects = '+objects);

		for(SObject obj:objects){
			Aggregated_History__c aggregatedHistory = findAggregatedHistory(aggregatedHistoryList, obj);
			if(aggregatedHistory==null){
				aggregatedHistory = createNewAggregatedHistory(obj);
				aggregatedHistoryList.add(aggregatedHistory);
			}

			String id = String.valueOf(obj.get('Id'));

			String valueStr = String.valueOf(obj.get('Value__c'));
			if(String.isBlank(valueStr)){
				valueStr = '0';
			}
			Decimal value = Decimal.valueOf(valueStr);

			if(obj instanceof Billing__c){
				aggregatedHistory.Billing__c += value;
				Map<String, Decimal> details = deserialize(aggregatedHistory.Billing_List__c);
				details.put(id, value);
				aggregatedHistory.Billing_List__c = JSON.serialize(details);
			}else if(obj instanceof IN_Billing__c){
				aggregatedHistory.IN_Billing__c += value;
				Map<String, Decimal> details = deserialize(aggregatedHistory.IN_Billing_List__c);
				details.put(id, value);
				aggregatedHistory.IN_Billing_List__c = JSON.serialize(details);
			}else if(obj instanceof Credit__c){
				aggregatedHistory.Credit__c += value;
				Map<String, Decimal> details = deserialize(aggregatedHistory.Credit_List__c);
				details.put(id, value);
				aggregatedHistory.Credit_List__c = JSON.serialize(details);
			}

			if(String.isBlank(aggregatedHistory.Id)){
				if(!exists(aggregatedHistoryListInsert, aggregatedHistory)){
					aggregatedHistoryListInsert.add(aggregatedHistory);
				}
			}else{
				if(!exists(aggregatedHistoryListUpdate, aggregatedHistory)){
					aggregatedHistoryListUpdate.add(aggregatedHistory);
				}
			}
		}

		System.debug('Aggregate aggregatedHistoryListInsert = '+aggregatedHistoryListInsert.size());
		System.debug('Aggregate aggregatedHistoryListUpdate = '+aggregatedHistoryListUpdate.size());
		
		if(!aggregatedHistoryListInsert.isEmpty()){
			insert aggregatedHistoryListInsert;
		}

		if(!aggregatedHistoryListUpdate.isEmpty()){
			update aggregatedHistoryListUpdate;
		}
	}

	public void deleteFromAggregate(List<SObject> objects){
		if(objects==null){
			throw new CustomException('Failed to delete from aggregate. List of objects is null');
		}
		if(objects.isEmpty()){
			throw new CustomException('Failed to delete from aggregate. List of objects is empty');
		}

		List<Aggregated_History__c> aggregatedHistoryList = queryAggregatedHistory(objects);

		Map<Id, Aggregated_History__c> aggregatedHistoryToUpdate = new Map<Id, Aggregated_History__c>();
		
		System.debug('Starting to delete from aggregate');
		System.debug('Existing aggregatedHistoryList = '+aggregatedHistoryList.size());

		for(SObject obj:objects){
			Boolean isRemoveOld = Boolean.valueOf(obj.get('Is_Remove_Old__c'));
			Aggregated_History__c aggregatedHistory = findAggregatedHistory(aggregatedHistoryList, obj);
			if(aggregatedHistory!=null){
				String id = String.valueOf(obj.get('Id'));

				String valueStr = String.valueOf(obj.get('Value__c'));
				if(String.isBlank(valueStr)){
					valueStr = '0';
				}
				Decimal value = Decimal.valueOf(valueStr);

				if(obj instanceof Billing__c){
					Map<String, Decimal> details = deserialize(aggregatedHistory.Billing_List__c);
					if(details.containsKey(id)){
						if(!isRemoveOld){
							aggregatedHistory.Billing__c -= value;
						}
						details.remove(id);
						aggregatedHistory.Billing_List__c = JSON.serialize(details);
						aggregatedHistoryToUpdate.put(aggregatedHistory.Id, aggregatedHistory);
					}
				}else if(obj instanceof IN_Billing__c){
					Map<String, Decimal> details = deserialize(aggregatedHistory.IN_Billing_List__c);
					if(details.containsKey(id)){
						if(!isRemoveOld){
							aggregatedHistory.IN_Billing__c -= value;
						}
						details.remove(id);
						aggregatedHistory.IN_Billing_List__c = JSON.serialize(details);
						aggregatedHistoryToUpdate.put(aggregatedHistory.Id, aggregatedHistory);
					}
				}else if(obj instanceof Credit__c){
					Map<String, Decimal> details = deserialize(aggregatedHistory.Credit_List__c);
					if(details.containsKey(id)){
						if(!isRemoveOld){
							aggregatedHistory.Credit__c -= value;
						}
						details.remove(id);
						aggregatedHistory.Credit_List__c = JSON.serialize(details);
						aggregatedHistoryToUpdate.put(aggregatedHistory.Id, aggregatedHistory);
					}
				}
			}
		}

		System.debug('Aggregate aggregatedHistoryToUpdate = '+aggregatedHistoryToUpdate.size());
		if(!aggregatedHistoryToUpdate.isEmpty()){
			update aggregatedHistoryToUpdate.values();
		}
	}

	private Map<String, Decimal> deserialize(String jsonStr){
		Map<String, Decimal> result;
		if(String.isBlank(jsonStr)){
			result = new Map<String, Decimal>();
		}else{
			result = (Map<String, Decimal>)JSON.deserialize(jsonStr, Map<String, Decimal>.class);
		}
		return result;
	}

	@testVisible
	private Boolean exists(List<Aggregated_History__c> aggregatedHistoryList, Aggregated_History__c aggregatedHistory){
		if(aggregatedHistoryList==null){
			throw new CustomException('Failed to determine exists aggregated history. Aggregated history list is null');
		}
		if(aggregatedHistory==null){
			throw new CustomException('Failed to determine exists aggregated history. Aggregated history is null');
		}
		for(Aggregated_History__c ah:aggregatedHistoryList){
			if(ah.BAN__c.equals(aggregatedHistory.BAN__c) && ah.Date__c==(aggregatedHistory.Date__c)){
				return true;
			}
		}
		return false;
	}

	@testVisible
	private Aggregated_History__c findAggregatedHistory(List<Aggregated_History__c> aggregatedHistoryList, SObject obj){
		if(aggregatedHistoryList==null){
			throw new CustomException('Failed to find aggregated history. Aggregated history list is null');
		}
		if(obj==null){
			throw new CustomException('Failed to find aggregated history. Object is null');
		}
		for(Aggregated_History__c aggregatedHistory:aggregatedHistoryList){
			if(aggregatedHistory.BAN__c.equals(String.valueOf(obj.get('BAN__c')))){
				Date objDate = Date.valueOf(obj.get('Date__c'));
				if(aggregatedHistory.Date__c==objDate){
					return aggregatedHistory;
				}
			}
		}
		return null;
	}

	@testVisible
	private Aggregated_History__c createNewAggregatedHistory(SObject obj){
		if(obj==null){
			throw new CustomException('Failed to create aggregated history. Object is null');
		}
		if(obj.get('Date__c')==null){
			throw new CustomException('Failed to create aggregated history. Date is null');
		}

		Aggregated_History__c aggregatedHistory = new Aggregated_History__c();
		aggregatedHistory.BAN__c = String.valueOf(obj.get('BAN__c'));
		aggregatedHistory.Date__c = Date.valueOf(obj.get('Date__c'));
		aggregatedHistory.Billing__c = 0;
		aggregatedHistory.IN_Billing__c = 0;
		aggregatedHistory.Credit__c = 0;
		aggregatedHistory.Unique__c = generateAggregatedHistoryIdentifier(obj);
		aggregatedHistory.Billing_List__c = JSON.serialize(new Map<String, Decimal>());

		return aggregatedHistory;
	}

	@testVisible
	private String generateAggregatedHistoryIdentifier(SObject obj){
		if(obj==null){
			throw new CustomException('Failed to generate aggregated history identifier. Object is null');
		}

		String banId = String.valueOf(obj.get('BAN__c'));
		Date objDate = Date.valueOf(obj.get('Date__c'));
		return generateAggregatedHistoryIdentifier(banId, Utils.formatDate(objDate, 'yyyy-MM-dd'));
	}

	@testVisible
	private String generateAggregatedHistoryIdentifier(String banId, String dateStr){
		if(String.isBlank(banId)){
			throw new CustomException('Failed to generate aggregated history identifier. BAN id is blank');
		}
		if(String.isBlank(dateStr)){
			throw new CustomException('Failed to generate aggregated history identifier. Date string is blank');
		}
		return banId +'--'+ dateStr;
	}

	@testVisible
	private List<Aggregated_History__c> queryAggregatedHistory(List<SObject> objects){
		if(objects==null){
			throw new CustomException('Failed to query aggregated history. List of objects is null');
		}
		if(objects.isEmpty()){
			throw new CustomException('Failed to query aggregated history. List of objects is empty');
		}

		Set<Id> banIds = new Set<Id>();
		for(SObject obj:objects){
			banIds.add(String.valueOf(obj.get('BAN__c')));
		}

		return [select 
					BAN__c, Date__c,  
					Billing__c, IN_Billing__c, Credit__c,
					Billing_List__c, IN_Billing_List__c, Credit_List__c
				from Aggregated_History__c 
				where BAN__c in :banIds
		];
	}
}