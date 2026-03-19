/* 
Created By          : 
Created On          : 
@description        : 
Test Class          : TrialStartBatchTest(100%)

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 08, 2023
@description        : I have added the test class coverage only.
*/
global class TrialStartBatch implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([Select Id,Name,Opportunity__r.Team_Lead__r.Email,Start_Date__c,End_Date__c,Trial_Type__c,Contact__c from Trial__c where Status__c='Accepted By HOD'  AND Trial_Type__c = 'Extension' AND (Start_Date__c=Today)]);
        
    }
    global void execute(Database.BatchableContext bc, List<Trial__c> recordList){
        List<Trial__c> updateTrialRecord = new List<Trial__c>();
        for(Trial__c trial : recordList){
            trial.Status__c = 'Trial Started';
            trial.isActive__c=true;
            trial.Extension_Available__c=true;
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