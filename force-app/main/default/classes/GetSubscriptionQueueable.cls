public class GetSubscriptionQueueable implements Queueable,Database.AllowsCallouts {
    public void execute(QueueableContext context) {
        try{ GetOrderBtach p = new  GetOrderBtach();database.executeBatch(p,1);}catch(exception ex){}      
    }
}