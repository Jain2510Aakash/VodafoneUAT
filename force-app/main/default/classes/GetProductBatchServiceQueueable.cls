public class GetProductBatchServiceQueueable Implements Queueable,Database.AllowsCallouts {
    public void execute(QueueableContext context) {
        try{ getProductBatch p = new getProductBatch();database.executeBatch(p,1);}catch(exception ex){}      
    }
}