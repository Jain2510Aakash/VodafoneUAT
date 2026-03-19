/*
Created By          : Sourav T
Created On          : Feb 15, 2024
@description        : 
Test Class          : getProductSKUBatchTest (83%)

Modification log --
Modified By         : Girikon (Sourav T)
Modified On         : Feb 15, 2024
@descrption         : This class is used to get the online service product from MPC and create  more product based on sku's value that we get  from api and update the record if already present (getProductSKUBatch).
*/
public class GetProductSKUBatch implements Database.Batchable<sObject>,Database.AllowsCallouts,Database.stateful {
    public String gsRecordTypeID = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
    public String accessToken;
    public String code = 'CFQ7TTC0N8SS';
    public List<String> errorMessages = new List<String>();
    public Map<String,Map<String,String>> prodCodeWProducts = new Map<String,Map<String,String>>();
    
    public  GetProductSKUBatch(String accesstoken){
        this.accessToken = accesstoken;
    }
    
    public List<Product2> start(Database.BatchableContext bc) {
        List<Product2>prodRecords = [SELECT ID, Family, ProductCode, RecordTypeId, Product_Unique_Code__c, SKU_ID__c, 
                                         Billing_Type__c, Term_Duration__c 
                                         FROM Product2 
                                         WHERE RecordTypeId = :gsRecordTypeID AND Family = 'OnlineService'
                                         ORDER BY ProductCode];
        for(Product2 prod : prodRecords) {
            Map<String,String> skuMap = prodCodeWProducts.get(prod.ProductCode);
            
            if (skuMap == null) {
                skuMap = new Map<String,String>();
            }
            
            String key = (prod.SKU_ID__c == null && prod.Billing_Type__c == null) ?
                prod.ProductCode+'_Blank' :
            (prod.ProductCode + ':' + prod.SKU_ID__c + ':' + prod.Billing_Type__c).toUpperCase();
            
            skuMap.put(key, prod.Id);
            prodCodeWProducts.put(prod.ProductCode, skuMap);
        }
        return prodRecords;
    }
    
    public void execute(Database.BatchableContext bc, List<Product2> prodRecords) {
        
        Map<String,Product2> prodMapToUpsert = new Map<String,Product2>();
        
        try {
            for(Product2 currentProd : prodRecords) {
                Http htt = new Http();
                HttpRequest request = new HttpRequest();
                request.setEndpoint('https://api.partnercenter.microsoft.com/v1/products'+'/' + currentProd.ProductCode + '/skus?country=PG');
                request.setMethod('GET');
                request.setHeader('Authorization','Bearer '+accessToken); 
                request.setHeader('Content-Type', 'contentType');
                request.setTimeout(120000);        
                HttpResponse response = htt.send(request);
                if (response.getStatusCode() == 200) {
                    SkuWrapper deserializeResponse = SkuWrapper.parse(response.getBody());
                    for(SkuWrapper.Items item :deserializeResponse.items) {
                        for(String suppbillCycle : item.supportedBillingCycles) {
                            String billCycle = (String.isBlank(suppbillCycle) || suppbillCycle.equalsIgnoreCase('None')) ? 'Monthly' : suppbillCycle;
                            String uniquecode = (item.productId+':'+Item.id+':'+billCycle).toUpperCase();
                            Product2 prod = new Product2();
                            prod.IsAddOn__c  =  item.DynamicAttributes.isAddon;
                            prod.Product_Unique_Code__c = uniquecode;
                            prod.Billing_Type__c = billCycle;							
                            prod.Minimum_Quantity__c = String.valueof(item.minimumQuantity);
                            prod.Maximum_Quantity_Available__c = String.valueof(item.maximumQuantity);  
                            prod.Is_Trail__c = item.isTrial;
                            
                            String Id = !prodCodeWProducts.get(currentProd.ProductCode).isEmpty() ? prodCodeWProducts.get(currentProd.ProductCode).containsKey(uniquecode) ? prodCodeWProducts.get(currentProd.ProductCode).get(uniquecode) : null : null;
                            
                            if(Id!=null) {
                                prod.Id = Id;
                            }
                            else {
                                String prodId = prodCodeWProducts.get(currentProd.ProductCode).get(currentProd.ProductCode+'_Blank');
                                if(prodId!=null) {
                                    prod.Id=prodId;
                                    prodCodeWProducts.get(currentProd.ProductCode).remove(currentProd.ProductCode+'_Blank');
                                }
                                prod.SKU_ID__c  =item.id;
                                prod.Name = item.title;
                                prod.ProductCode=   item.productId;
                                prod.Description = item.description;
                                prod.Family='OnlineService';
                                prod.recordtypeid = gsRecordTypeID;
                            }
                            if(!prodMapToUpsert.containsKey(uniquecode)) {
                                prodMapToUpsert.put(uniquecode,prod);
                            }
                        }
                    }
                }
                else {
                    throw new getProductSKUException('Request Failed!! Status Code: ' +response.getStatusCode() + 
                                                     'Status: ' + response.getStatus() +
                                                     'Body: ' + response.getBody());
                }
            }
            if(!prodMapToUpsert.isEmpty()) {
                Database.upsertResult[] result = Database.UPSERT(prodMapToUpsert.values(),false);
                for(Database.upsertResult res : result) {
                    if(!res.isSuccess()) {
                        String error = '';
                        for(Database.Error err : res.getErrors()) {
                            error += 'Error: '+ err.getMessage() + '<br>';
                        }
                        if(String.isNotEmpty(error)) {
                            errorMessages.add(error);
                        }
                    }
                }
            }
        }
        catch (Exception e) {
            System.debug(LoggingLevel.Error,'Exception: '+e.getMessage()+' \n Line: '+e.getLineNumber()+'\n Cause: '+e.getCause()+
                        '\n Stack trace: '+e.getStackTraceString());
        }
    }
    
    public void finish(Database.BatchableContext bc) {  
         if(!errorMessages.isEmpty()) {
            String mailBody = '<h3>Below are the errors:</h3><br>';
            for(String error : errorMessages) {
                mailBody += error + '<br>';
            }
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {'sourav.thapliyal@girikon.com'};
                mail.setToAddresses(toAddresses);
            mail.setSubject('Error Logs for checkProductMsAvaBatch Batch');
            mail.setHTMLBody(mailBody);
            Messaging.SendEmailResult[] results = Messaging.sendEmail(
                new Messaging.SingleEmailMessage[] { mail });
        }
        CheckProductMsAvaBatch getRecs = new CheckProductMsAvaBatch(''+accessToken);
        database.executeBatch(getRecs,60);
    }
    
    public class GetProductSKUException extends Exception {
        
    }
}