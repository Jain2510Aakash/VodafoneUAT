global class GetCustomerQueableSchedule Implements Schedulable ,Database.AllowsCallouts{
    global void execute(SchedulableContext ctx) {
        try{ ID jobID = System.enqueueJob(new GetCustomerQueueqble());system.debug(loggingLevel.Info,'Job Id: '+jobID);}catch(exception ex){}
    }
}