/*
Created By          : 
Created On          : 
@description        : 
Test Class          : getProductBatchTest (87%)

Modification log --
Modified By         : Girikon (Rohit Dua)
Modified On         : Oct 10, 2023
@descrption         : This class is used to get the online service product from MPC and create product record in salesforce (getProductBatch).
*/

global class getProductBatch implements Database.Batchable<sObject>,Database.AllowsCallouts,Database.Stateful {
    public string access_token = getAccesstoken.GetaccessTokenCallout();
    public String query = 'SELECT ID,Family,ProductCode FROM Product2 LIMIT 1';    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext BC, List<Product2> prodRecords) {
        
        GetProductMS.getProducts();
    }
    
    global void finish(Database.BatchableContext BC){  
        GetProductSKUBatch getRecs = new GetProductSKUBatch(''+access_token);
        database.executeBatch(getRecs,30);
    }
}