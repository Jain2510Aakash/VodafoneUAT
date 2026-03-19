global class GetSubscriptionBtachSchedule Implements Schedulable ,Database.AllowsCallouts{
    
    global void execute(SchedulableContext ctx) {
        try{ ID jobID = System.enqueueJob(new getSubscriptionQueueable());system.debug(loggingLevel.Info,'Job Id: '+jobID);}catch(exception ex){}
    }
}