global class getProductBatchServiceScheduler Implements Schedulable ,Database.AllowsCallouts{
    
    global void execute(SchedulableContext ctx) {
        try{ID jobID = System.enqueueJob(new GetProductBatchServiceQueueable());system.debug(loggingLevel.Info,'Job Id: '+jobID);}catch(exception ex){}
    }
}