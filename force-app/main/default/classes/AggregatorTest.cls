@isTest
private class AggregatorTest {

	//Most of the test scenarios are hanled in the other unit tests 
	// for triggers
	// Here just testing some missing error hanhling scenarios

	
	@isTest static void testAggregateError_1() {
		Aggregator agg = new Aggregator();
		try{
			agg.aggregate(null);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to aggregate. List of objects is null', ce.getMessage());
		}
	}
	
	@isTest static void testAggregateError_2() {
		Aggregator agg = new Aggregator();
		try{
			agg.aggregate(new List<SObject>());
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to aggregate. List of objects is empty', ce.getMessage());
		}
	}
	
	@isTest static void testAggregateError_3() {
		Account a = TestHelper.createAccount();
		List<Account> accs = new List<Account>();
		accs.add(a);

		Aggregator agg = new Aggregator();
		try{
			agg.aggregate(accs);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to aggregate. Unsupported object type', ce.getMessage());
		}
	}
	
	@isTest static void testAggregateValueNull() {
		Account acc = TestHelper.createAccount();
		BAN__c ban = TestHelper.createBAN(acc);

		Credit__c c = TestHelper.createCredit(ban);
		List<Credit__c> credits = new List<Credit__c>();
		credits.add(c);

		Aggregator agg = new Aggregator();
		agg.aggregate(credits);
	}
	
	@isTest static void testDeleteFromAggregateError_1() {
		Aggregator agg = new Aggregator();
		try{
			agg.deleteFromAggregate(null);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to delete from aggregate. List of objects is null', ce.getMessage());
		}
	}
	
	@isTest static void testDeleteFromAggregateError_2() {
		Aggregator agg = new Aggregator();
		try{
			agg.deleteFromAggregate(new List<SObject>());
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to delete from aggregate. List of objects is empty', ce.getMessage());
		}
	}
	
	@isTest static void testDeleteFromAggregateValueNull() {
		Account acc = TestHelper.createAccount();
		BAN__c ban = TestHelper.createBAN(acc);

		Credit__c c1 = TestHelper.createCredit(ban);

		Credit__c c = new Credit__c(Date__c=Date.newInstance(2017, 1, 1), BAN__c=ban.Id, Is_Remove_Old__c=false);
		List<Credit__c> credits = new List<Credit__c>();
		credits.add(c);

		Aggregator agg = new Aggregator();
		agg.deleteFromAggregate(credits);
	}

	@isTest static void testExistsError_1() {
		Aggregator agg = new Aggregator();
		try{
			agg.exists(null, null);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to determine exists aggregated history. Aggregated history list is null', ce.getMessage());
		}
	}

	@isTest static void testExistsError_2() {
		Aggregator agg = new Aggregator();
		try{
			agg.exists(new List<Aggregated_History__c>(), null);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to determine exists aggregated history. Aggregated history is null', ce.getMessage());
		}
	}

	@isTest static void testFindAggregatedHistoryError_1() {
		Aggregator agg = new Aggregator();
		try{
			agg.findAggregatedHistory(null, null);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to find aggregated history. Aggregated history list is null', ce.getMessage());
		}
	}

	@isTest static void testFindAggregatedHistoryError_2() {
		Aggregator agg = new Aggregator();
		try{
			agg.findAggregatedHistory(new List<Aggregated_History__c>(), null);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to find aggregated history. Object is null', ce.getMessage());
		}
	}

	@isTest static void testCreateNewAggregatedHistoryError_1() {
		Aggregator agg = new Aggregator();
		try{
			agg.createNewAggregatedHistory(null);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to create aggregated history. Object is null', ce.getMessage());
		}
	}

	@isTest static void testCreateNewAggregatedHistoryError_2() {
		Credit__c c = new Credit__c();

		Aggregator agg = new Aggregator();
		try{
			agg.createNewAggregatedHistory(c);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to create aggregated history. Date is null', ce.getMessage());
		}
	}

	@isTest static void testCreateNewAggregatedHistoryDate() {
		Account acc = TestHelper.createAccount();
		BAN__c ban = TestHelper.createBAN(acc);

		Credit__c c = new Credit__c();
		c.Date__c = Date.newInstance(2016, 12, 1);
		c.BAN__c = ban.Id;
		
		Aggregator agg = new Aggregator();
		
		Aggregated_History__c ah = agg.createNewAggregatedHistory(c);
		System.assertEquals(Date.newInstance(2016, 12, 1), ah.Date__c);
	}

	@isTest static void testCreateNewAggregatedHistoryDate_2() {
		Account acc = TestHelper.createAccount();
		BAN__c ban = TestHelper.createBAN(acc);

		Credit__c c = new Credit__c();
		c.Date__c = Date.newInstance(2017, 2, 1);
		c.BAN__c = ban.Id;
		
		Aggregator agg = new Aggregator();
		
		Aggregated_History__c ah = agg.createNewAggregatedHistory(c);
		System.assertEquals(Date.newInstance(2017, 2, 1), ah.Date__c);
	}

	@isTest static void testGenerateAggregatedHistoryIdentifierError_1() {
		Aggregator agg = new Aggregator();
		try{
			agg.generateAggregatedHistoryIdentifier(null);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to generate aggregated history identifier. Object is null', ce.getMessage());
		}
	}

	@isTest static void testGenerateAggregatedHistoryIdentifierError_2() {
		Aggregator agg = new Aggregator();
		try{
			agg.generateAggregatedHistoryIdentifier(null, null);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to generate aggregated history identifier. BAN id is blank', ce.getMessage());
		}
	}

	@isTest static void testGenerateAggregatedHistoryIdentifierError_3() {
		Aggregator agg = new Aggregator();
		try{
			agg.generateAggregatedHistoryIdentifier('banId', null);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to generate aggregated history identifier. Date string is blank', ce.getMessage());
		}
	}

	@isTest static void testQueryAggregatedHistoryError_1() {
		Aggregator agg = new Aggregator();
		try{
			agg.queryAggregatedHistory(null);
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to query aggregated history. List of objects is null', ce.getMessage());
		}
	}

	@isTest static void testQueryAggregatedHistoryError_2() {
		Aggregator agg = new Aggregator();
		try{
			agg.queryAggregatedHistory(new List<SObject>());
			System.assert(false); // expecting error
		}catch(CustomException ce){
			System.assertEquals('Failed to query aggregated history. List of objects is empty', ce.getMessage());
		}
	}
}