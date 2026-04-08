@IsTest(SeeAllData=true)
private class CommissionBatchPDFController_Test {

    private static final Id EXISTING_MP_ID = (Id) 'a3eQ9000000UJejIAG';

    private static Commission_Batch__c createTempBatch(String payeeRole, Integer runSeq) {
        Commission_Batch__c b = new Commission_Batch__c();
        b.Period__c = 'December-2025';
        b.Payee_Role__c = payeeRole;
        b.Run_Sequence__c = runSeq;
        b.Status__c = 'Draft';

        // REQUIRED in your org (you already fixed earlier)
        b.Monthly_Performance_c__c = EXISTING_MP_ID;

        if (Schema.sObjectType.Commission_Batch__c.fields.getMap().containsKey('Stream__c')) {
            b.put('Stream__c', 'ICT');
        }

        insert b;
        return b;
    }

    private static Connection_Tracking__c getAnyConn() {
        List<Connection_Tracking__c> cts = [
            SELECT Id
            FROM Connection_Tracking__c
            WHERE Stream__c = 'ICT'
            AND Commission_Qualifications_Status__c = 'Qualified'
            LIMIT 1
        ];
        if (!cts.isEmpty()) return cts[0];

        cts = [SELECT Id FROM Connection_Tracking__c LIMIT 1];
        System.assert(!cts.isEmpty(), 'No Connection_Tracking__c exists in this org for SeeAllData test.');
        return cts[0];
    }

    private static Commission_Line__c createReadyLine(Id batchId, Id connId) {
        Commission_Line__c ln = new Commission_Line__c();
        ln.Commission_Batch__c = batchId;
        ln.Connection_Tracking__c = connId;

        // REQUIRED FIELDS (from your org error)
        ln.Monthly_Performance__c = EXISTING_MP_ID;
        ln.Payee_Role__c = 'BAM';
        ln.Period__c = 'December-2025';

        // Optional / helpful fields
        if (Schema.sObjectType.Commission_Line__c.fields.getMap().containsKey('Eligibility_Status__c')) {
            Boolean hasReady = false;
            for (Schema.PicklistEntry pe : Commission_Line__c.Eligibility_Status__c.getDescribe().getPicklistValues()) {
                if (pe.isActive() && pe.getValue() == 'Ready') { hasReady = true; break; }
            }
            if (hasReady) ln.put('Eligibility_Status__c', 'Ready');
        }

        if (Schema.sObjectType.Commission_Line__c.fields.getMap().containsKey('Revenue_Base__c')) ln.put('Revenue_Base__c', 55000);
        if (Schema.sObjectType.Commission_Line__c.fields.getMap().containsKey('Commission_Amount__c')) ln.put('Commission_Amount__c', 100);
        if (Schema.sObjectType.Commission_Line__c.fields.getMap().containsKey('Audit_Text__c')) ln.put('Audit_Text__c', 'Test audit');
        if (Schema.sObjectType.Commission_Line__c.fields.getMap().containsKey('Unique_Key__c')) ln.put('Unique_Key__c', 'December-2025-' + connId + '-BAM-CTRL');

        insert ln;
        return ln;
    }

    @IsTest
    static void test_controller_and_generator_ops_finance() {
        Connection_Tracking__c ct = getAnyConn();

        Commission_Batch__c b = createTempBatch('BAM', 1001);
        createReadyLine(b.Id, ct.Id);

        // ---- Controller coverage ----
        Test.setCurrentPage(Page.CommissionBatch_OpsPDF);
        ApexPages.currentPage().getParameters().put('id', b.Id);

        CommissionBatchPDFController ctrl = new CommissionBatchPDFController();
        System.assertNotEquals(null, ctrl.batchRec);
        System.assertEquals(b.Id, ctrl.batchRec.Id);
        System.assert(ctrl.lines != null, 'Lines list should not be null');

        // ---- Generator coverage OPS + FINANCE ----
        CommissionBatchPdfGenerator.Request reqOps = new CommissionBatchPdfGenerator.Request();
        reqOps.batchId = b.Id;
        reqOps.pdfType = 'OPS';

        CommissionBatchPdfGenerator.Request reqFin = new CommissionBatchPdfGenerator.Request();
        reqFin.batchId = b.Id;
        reqFin.pdfType = 'FINANCE';

        Test.startTest();
        List<CommissionBatchPdfGenerator.Response> res =
            CommissionBatchPdfGenerator.generate(new List<CommissionBatchPdfGenerator.Request>{ reqOps, reqFin });
        Test.stopTest();

        System.assertEquals(2, res.size());
        System.assertEquals(true, res[0].success, res[0].message);
        System.assertEquals(true, res[1].success, res[1].message);
    }

    @IsTest
    static void test_generator_invalid_and_null_branches() {
        Commission_Batch__c b = createTempBatch('BAM', 1002);

        CommissionBatchPdfGenerator.Request bad = new CommissionBatchPdfGenerator.Request();
        bad.batchId = b.Id;
        bad.pdfType = 'WRONG';

        CommissionBatchPdfGenerator.Request missing = new CommissionBatchPdfGenerator.Request();
        missing.batchId = null;
        missing.pdfType = 'OPS';

        List<CommissionBatchPdfGenerator.Response> res =
            CommissionBatchPdfGenerator.generate(new List<CommissionBatchPdfGenerator.Request>{ bad, missing, null });

        System.assertEquals(3, res.size());

        System.assertEquals(false, res[0].success);
        System.assert(res[0].message.contains('pdfType must be OPS or FINANCE'));

        System.assertEquals(false, res[1].success);
        System.assert(res[1].message.contains('batchId is required'));

        System.assertEquals(false, res[2].success);
        System.assert(res[2].message.contains('Request is required'));
    }
}