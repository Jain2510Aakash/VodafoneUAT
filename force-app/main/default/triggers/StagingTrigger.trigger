trigger StagingTrigger on Staging__c (after insert) {
  if(Trigger.isAfter && Trigger.isInsert){
    try{
      System.debug('Trigger calls to upsert BANs');
      StagingTriggerClass.upsertBANs(Trigger.new);
      
      System.debug('Trigger calls to upsert MSISDNs');
      StagingTriggerClass.upsertMSISDNs(Trigger.new);

      System.debug('Trigger calls to insert billing records');
      StagingTriggerClass.insertBilling(Trigger.new);

      System.debug('Trigger calls to insert usage records');
      StagingTriggerClass.insertUsage(Trigger.new);
    }catch(Exception e){
      System.debug(Logginglevel.ERROR, 'Error '+e);
      throw e;
    }finally{
      StagingTriggerClass.deleteStagingRecords(Trigger.new);
    }
  }
}