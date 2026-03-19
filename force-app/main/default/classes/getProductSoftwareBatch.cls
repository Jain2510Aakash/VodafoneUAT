/*
Created By          : 
Created On          : 
@description        : 
Test Class          : getProductSoftwareBatchTest (87%)

Modification log --
Modified By         : Girikon (Rohit Dua)
Modified On         : Oct 10, 2023
@descrption         : This class is used to get the Software product from MPC and create product record in salesforce (getProductBatch).
*/
global class getProductSoftwareBatch implements Database.Batchable<sObject>,Database.AllowsCallouts {
    
    public string access_token = getAccesstoken.GetaccessTokenCallout();
    public String query = 'Select ID,Family,ProductCode from Product2 limit 1';
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext BC, List<product2> prodRecords) {
        GetProductSoftwareMS.getProducts();
        
    }
    
    
    global void finish(Database.BatchableContext BC){ 
        GetProductSKUBatchSoftware getRecs = new GetProductSKUBatchSoftware(''+access_token);
        database.executeBatch(getRecs,60);
    }
}