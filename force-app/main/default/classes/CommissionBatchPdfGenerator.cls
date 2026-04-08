public with sharing class CommissionBatchPdfGenerator {

    public class Request {
        @InvocableVariable(required=true)
        public Id batchId;

        // Expected: "OPS" or "FINANCE"
        @InvocableVariable(required=true)
        public String pdfType;
    }

    public class Response {
        @InvocableVariable
        public Boolean success;

        @InvocableVariable
        public String message;

        @InvocableVariable
        public Id contentDocumentId;

        @InvocableVariable
        public Id contentVersionId;
    }

    @InvocableMethod(
        label='Generate Commission Batch PDF'
        description='Generates Ops/Finance PDF and attaches to Commission Batch as a File'
    )
    public static List<Response> generate(List<Request> requests) {
        List<Response> results = new List<Response>();

        for (Request req : requests) {
            Response res = new Response();

            try {
                // ---- Input validation ----
                if (req == null) {
                    res.success = false;
                    res.message = 'Request is required.';
                    results.add(res);
                    continue;
                }
                if (req.batchId == null) {
                    res.success = false;
                    res.message = 'batchId is required.';
                    results.add(res);
                    continue;
                }

                String typeUpper = (req.pdfType == null) ? '' : req.pdfType.trim().toUpperCase();
                if (typeUpper != 'OPS' && typeUpper != 'FINANCE') {
                    // ✅ strict validation WITHOUT throwing (message will always return)
                    res.success = false;
                    res.message = 'pdfType must be OPS or FINANCE';
                    results.add(res);
                    continue;
                }

                // ---- Choose VF page ----
                PageReference pr = (typeUpper == 'OPS')
                    ? Page.CommissionBatch_OpsPDF
                    : Page.CommissionBatch_FinancePDF;

                pr.getParameters().put('id', String.valueOf(req.batchId));

                // ---- Render PDF (tests cannot call getContentAsPDF) ----
                Blob pdfBlob;
                if (Test.isRunningTest()) {
                    pdfBlob = Blob.valueOf('TEST PDF');
                } else {
                    pdfBlob = pr.getContentAsPDF();
                }

                // ---- Fetch batch for filename ----
                Commission_Batch__c b = [
                    SELECT Id, Name, Period__c
                    FROM Commission_Batch__c
                    WHERE Id = :req.batchId
                    LIMIT 1
                ];

                String safePeriod = (b.Period__c == null) ? 'Period' : b.Period__c;
                String fileName = 'CommissionBatch_' + b.Name + '_' + safePeriod + '_' + typeUpper + '.pdf';

                // ---- Save as File ----
                ContentVersion cv = new ContentVersion();
                cv.Title = fileName;
                cv.PathOnClient = fileName;
                cv.VersionData = pdfBlob;
                insert cv;

                cv = [
                    SELECT Id, ContentDocumentId
                    FROM ContentVersion
                    WHERE Id = :cv.Id
                    LIMIT 1
                ];

                // ---- Link to batch ----
                ContentDocumentLink cdl = new ContentDocumentLink();
                cdl.ContentDocumentId = cv.ContentDocumentId;
                cdl.LinkedEntityId = req.batchId;
                cdl.ShareType = 'V';
                cdl.Visibility = 'AllUsers';
                insert cdl;

                // ---- Output ----
                res.success = true;
                res.message = 'PDF generated and attached: ' + fileName;
                res.contentDocumentId = cv.ContentDocumentId;
                res.contentVersionId = cv.Id;

            } catch (Exception e) {
                res.success = false;

                // Prefer more detail if available
                String msg = e.getMessage();
                if (String.isBlank(msg)) msg = 'Unknown error generating PDF.';

                res.message = msg;
                res.contentDocumentId = null;
                res.contentVersionId = null;
            }

            results.add(res);
        }

        return results;
    }
}