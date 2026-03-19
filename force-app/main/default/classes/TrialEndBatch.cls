/* 
Created By          : 
Created On          : 
@description        : 
Test Class          : TrialEndBatchTest(100%)

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 08, 2023
@description        : I have added the test class coverage only.
*/
global class TrialEndBatch implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([Select Id,Name,isActive__c,X2_Days_Before_Exp__c,End_Date__c,Opportunity__r.Owner.Email,Contact__c from Trial__c where Status__c='Trial Started' AND (End_Date__c=Yesterday)]);
        
    }
    global void execute(Database.BatchableContext bc, List<Trial__c> recordList){
        List<Trial__c> updateTrialRecord = new List<Trial__c>();
        for(Trial__c trial : recordList){
            trial.Status__c = 'Trial End';
            trial.isActive__c=false;
            updateTrialRecord.add(trial);
            
        }
        if(!updateTrialRecord.isEmpty()){
            update updateTrialRecord;
        }
        System.debug('updateTrialRecord>>>>>>>'+updateTrialRecord);
    }
    global void finish(Database.BatchableContext bc){
        // execute any post-processing operations
    }
}