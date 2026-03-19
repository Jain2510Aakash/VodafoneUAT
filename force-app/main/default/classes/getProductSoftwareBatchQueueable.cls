public class getProductSoftwareBatchQueueable Implements Queueable,Database.AllowsCallouts {
    public void execute(QueueableContext context) {
        try{ getProductSoftwareBatch p = new getProductSoftwareBatch();database.executeBatch(p,1);}catch(exception ex){}      
    }
}