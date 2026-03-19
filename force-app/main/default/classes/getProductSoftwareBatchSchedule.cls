global class getProductSoftwareBatchSchedule Implements Schedulable ,Database.AllowsCallouts{
    
    global void execute(SchedulableContext ctx) {
        try{ID jobID = System.enqueueJob(new getProductSoftwareBatchQueueable());system.debug(loggingLevel.Info,'Job Id: '+jobID);}catch(exception ex){}
    }
}