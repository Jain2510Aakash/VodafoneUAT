public with sharing class CommissionBatchPDFController {
    public Commission_Batch__c batchRec { get; private set; }
    public List<Commission_Line__c> lines { get; private set; }

    public CommissionBatchPDFController() {
        Id batchId = ApexPages.currentPage().getParameters().get('id');
        if (batchId == null) {
            throw new AuraHandledException('Missing batch id.');
        }

        batchRec = [
            SELECT Id, Name, Period__c, Payee_Role__c, Run_Sequence__c, Status__c,
                   Ready_Count__c, CreatedDate
            FROM Commission_Batch__c
            WHERE Id = :batchId
            LIMIT 1
        ];

        // Ready lines only in PDF, as per your requirement
        lines = [
            SELECT Id, Name, Eligibility_Status__c, Hold_Reason__c,
                   Revenue_Base__c, Commission_Amount__c, Audit_Text__c,
                   Connection_Tracking__c,
                   Connection_Tracking__r.Name,
                   Connection_Tracking__r.Stream__c,
                   Connection_Tracking__r.Account_Manager_Split_Ratio__c,
                   Connection_Tracking__r.ICT_Sales_Rep_Split_Ratio__c,
                   Connection_Tracking__r.Cust_Name__c,
                   Connection_Tracking__r.Cust_Name__r.Name
            FROM Commission_Line__c
            WHERE Commission_Batch__c = :batchId
              AND Eligibility_Status__c = 'Ready'
            ORDER BY CreatedDate ASC
        ];
    }
}