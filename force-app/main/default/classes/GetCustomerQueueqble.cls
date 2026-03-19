public class GetCustomerQueueqble implements Queueable,Database.AllowsCallouts {
    public void execute(QueueableContext context) {
        try{ getCustomerBatch p = new getCustomerBatch();database.executeBatch(p,1);}catch(exception ex){}      
    }
}