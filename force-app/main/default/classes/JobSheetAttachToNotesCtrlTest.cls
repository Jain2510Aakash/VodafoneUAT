@IsTest
private class JobSheetAttachToNotesCtrlTest {

    @IsTest
    static void testAttachPdf() {

        // 1️⃣ Create Account with required fields
        Account a = new Account(
            Name = 'Test Account',
            Industry = 'Manufacturing, Retail & Wholesale',
            Team_Lead__c = '0055g00000EF4exAAD'
        );
        insert a;

        // 2️⃣ Create Corporate Project linked to Account
        Corporate_Project__c cp = new Corporate_Project__c();
        cp.Customer_Name__c = a.Id; // lookup to Account
        insert cp;

        // 3️⃣ Execute PDF attach logic
        Test.startTest();
        Test.setCurrentPage(Page.VodafonePNG_JobSheet_AttachNote);
        ApexPages.currentPage().getParameters().put('id', cp.Id);

        JobSheetAttachToNotesCtrl c = new JobSheetAttachToNotesCtrl();
        PageReference out = c.run();
        Test.stopTest();

        // 4️⃣ Validate attachment
        List<Attachment> atts = [
            SELECT Id, Name, ParentId
            FROM Attachment
            WHERE ParentId = :cp.Id
        ];

        System.assertEquals(1, atts.size(), 'Attachment should be created');

        // 5️⃣ Validate filename logic
        System.assert(
            atts[0].Name.contains('Test_Account') || atts[0].Name.contains('Test Account'),
            'Filename should include the Account name'
        );
    }
}