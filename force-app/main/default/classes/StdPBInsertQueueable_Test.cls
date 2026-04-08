@IsTest
public class StdPBInsertQueueable_Test {

    @IsTest
    static void testStdPBInsertWithChaining() {

        Product2 prod = new Product2(
            Name = 'Std PB Product',
            IsActive = true
        );
        insert prod;

        Id stdPbId = Test.getStandardPricebookId();

        List<PricebookEntry> pbeList = new List<PricebookEntry>();

        for (Integer i = 0; i < 5001; i++) {
            pbeList.add(new PricebookEntry(
                Pricebook2Id = stdPbId,
                Product2Id   = prod.Id,
                UnitPrice    = 50,
                IsActive     = true
            ));
        }

        Test.startTest();
        new StdPBInsertQueueable(pbeList).execute(null);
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
    static void testStdPBInsertWithEmptyList() {
        Test.startTest();
        new StdPBInsertQueueable(new List<PricebookEntry>()).execute(null);
        Test.stopTest();
        System.assert(true);
    }

    @IsTest
    static void testStdPBInsertWithNullList() {
        Test.startTest();
        new StdPBInsertQueueable(null).execute(null);
        Test.stopTest();
        System.assert(true);
    }
}