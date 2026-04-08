/*****
* Modified by Aakash Jain[06-01-2026]
* Test Class: ResellerPBEntriesUpsert_Test(94%)
* Description: 
* Referenced From : PriceBookHandler
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================

****************************************************/
public class ResellerPBEntriesUpsert implements Queueable {
    
    private List<PricebookEntry> records;
    private static final Integer CHUNK_SIZE = 5000;
    
    public ResellerPBEntriesUpsert(List<PricebookEntry> records) {
        this.records = records;
    }
    
    public void execute(QueueableContext context) {
        
        if (records == null || records.isEmpty()) {
            return;
        }
        
        List<PricebookEntry> currentChunk = new List<PricebookEntry>();
        Integer endIndex = Math.min(CHUNK_SIZE, records.size());
        
        for (Integer i = 0; i < endIndex; i++) {
            currentChunk.add(records[i]);
        }
        
        try {
            Database.upsert(currentChunk, false);
        } catch (Exception ex) {
            System.debug('Upsert failed: ' + ex.getMessage());
        }
        
        // Prepare remaining records
        if (records.size() > endIndex) {
            
            List<PricebookEntry> remaining = new List<PricebookEntry>();
            
            for (Integer i = endIndex; i < records.size(); i++) {
                remaining.add(records[i]);
            }
            
            // Chain next job (new transaction)
            System.enqueueJob(new ResellerPBEntriesUpsert(remaining));
        }
    }
}