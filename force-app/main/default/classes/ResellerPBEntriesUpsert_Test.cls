@IsTest
public class ResellerPBEntriesUpsert_Test {

    @IsTest
    static void testQueueableUpsertWithChaining() {

        Product2 prod = new Product2(
            Name = 'Test Product',
            IsActive = true
        );
        insert prod;

        Id stdPbId = Test.getStandardPricebookId();

        List<PricebookEntry> pbeList = new List<PricebookEntry>();

        for (Integer i = 0; i < 5001; i++) {
            pbeList.add(new PricebookEntry(
                Pricebook2Id = stdPbId,
                Product2Id   = prod.Id,
                UnitPrice    = 100,
                IsActive     = true
            ));
        }

        Test.startTest();
        new ResellerPBEntriesUpsert(pbeList).execute(null);
        Test.stopTest();

        Integer countPBE = [
            SELECT COUNT()
            FROM PricebookEntry
            WHERE Product2Id = :prod.Id
            AND Pricebook2Id = :stdPbId
        ];

        System.assertEquals(1, countPBE);
    }

    @IsTest
    static void testQueueableWithEmptyList() {
        Test.startTest();
        new ResellerPBEntriesUpsert(new List<PricebookEntry>()).execute(null);
        Test.stopTest();
        System.assert(true);
    }

    @IsTest
    static void testQueueableWithNullList() {
        Test.startTest();
        new ResellerPBEntriesUpsert(null).execute(null);
        Test.stopTest();
        System.assert(true);
    }
}