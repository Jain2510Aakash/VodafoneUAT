/*
Created By          : Sourav T
Created On          : Feb 15, 2024
@description        : 
Test Class          : CheckProductMsAvaBatchSoftwareTest (85%)

Modification log --
Modified By         : Girikon (Sourav T)
Modified On         : Feb 15, 2024
@descrption         : This class is used to get the online service product from MPC and create  more product based on billing and  terms value that we get  from api and update the record if already present (CheckProductMsAvaBatch).
*/
public class CheckProductMsAvaBatchSoftware implements Database.Batchable<sObject>,Database.AllowsCallouts,database.stateful {
    public String gsRecordTypeID = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
    public string accessToken;  
    public Map<String,Map<String,Product2>> prodCodeWProducts = new Map<String,Map<String,Product2>>();
    public List<String> errorMessages = new List<String>();
    public  CheckProductMsAvaBatchSoftware (String accesstoken){
        this.accessToken = accesstoken;
    }
    public string code= 'DG7GMGF0D5VX';
    public List<Product2> start(Database.BatchableContext bc) {
       	List<Product2> prodRecords = [SELECT ID,Family,ProductCode,SKU_ID__c,Product_Unique_Code__c,Product_Unique_Code_With_Duration__c, Billing_Type__c, Name, 
                                         Description, IsAddOn__c, Term_Duration__c,Maximum_Quantity_Available__c, Minimum_Quantity__c,Segment__c 
                                         FROM Product2 
                                         WHERE RecordTypeId = :gsRecordTypeID AND Family = 'software'
                                         ORDER BY ProductCode];
        for(Product2 prod : prodRecords) {
            Map<String,Product2> skuMap = prodCodeWProducts.get(prod.ProductCode);
             String key;
            
            if (skuMap == null) {
                skuMap = new Map<String,Product2>();
            }
            
            if(String.isEmpty(prod.Product_Unique_Code_With_Duration__c)) {
                key = (prod.ProductCode + ':' + prod.SKU_ID__c + ':' + prod.Billing_Type__c).toUpperCase();
            }
            else {
                List<String> keySplit = prod.Product_Unique_Code_With_Duration__c.split(':');
                if(keySplit.size() == 5) {
                    key = prod.Product_Unique_Code_With_Duration__c;
                }
                else {
                    key = (prod.ProductCode + ':' + prod.SKU_ID__c + ':' + prod.Billing_Type__c).toUpperCase();
                }
            }
            skuMap.put(key, prod);
            prodCodeWProducts.put(prod.ProductCode, skuMap);
        }
        system.debug('prodCodeWProducts: '+prodCodeWProducts);
        return prodRecords;
    }
    
    public void execute(Database.BatchableContext bc, List<Product2> prodRecords) {
        Map<String,Product2> prodMapToUpsert = new Map<String,Product2>();
        Set<Id> usedProdId = new Set<Id>();
        
        try {
            String uCodePart1,uCodePart2,key,billing;
            Http htt = new Http();
            HttpRequest request = new HttpRequest();
            HttpResponse response;
            for(Product2 prod : prodRecords) {
                request.setEndpoint('https://api.partnercenter.microsoft.com/v1/products/'+ prod.ProductCode +'/skus/'+ prod.SKU_ID__c +'/availabilities?country=PG');
                request.setMethod('GET');
                request.setHeader('Authorization','Bearer '+accessToken); 
                request.setHeader('Content-Type', 'contentType');
                request.setTimeout(120000);        
                response = htt.send(request);
                if (response.getStatusCode() == 200) {
                    List<ProductAvaibilitesWrapper.items> prodAPIRes = new List<ProductAvaibilitesWrapper.items>();
                    prodAPIRes.addAll(deserializeResponse(response.getBody()));
                    for(Integer i=0 ; i < prodAPIRes.size() ; i++) {
                        billing = prodAPIRes[i].terms[0].billingCycle;
                        billing = (billing == 'OneTime' || billing == 'one_time') ? 'one_time' : billing;
                        billing = (String.isBlank(billing) || billing == 'None') ? 'Monthly' : billing;
                        uCodePart1 = (prodAPIRes[i].productId + ':' + prodAPIRes[i].skuId + ':' + billing).toUpperCase();
                        uCodePart2 = (prodAPIRes[i].terms[0].duration + ':' + prodAPIRes[i].segment).toUpperCase();
                        key = uCodePart1 + ':' + uCodePart2;
                        Product2 prodObj = new Product2(
                            Name = prodAPIRes[i].sku.title,
                            Description = prodAPIRes[i].sku.description,
                            isPurchasable__c = prodAPIRes[i].isPurchasable,
                            isRenewable__c = prodAPIRes[i].isRenewable,
                            CatalogItemId__c = prodAPIRes[i].catalogItemId,
                            Segment__c = prodAPIRes[i].Segment,
                            Supported_Billing_Frequency__c = String.join(prodAPIRes[i].sku.supportedBillingCycles, ';'),
                            Product_Unique_Code_With_Duration__c = key,
                            Term_Duration__c = prodAPIRes[i].terms[0].duration,
                            Billing_Type__c = billing
                        );
                        
                        String Id,keyId;
                        
                        keyId = prodCodeWProducts.get(prod.ProductCode).containsKey(key) ? 
                            !usedProdId.contains(prodCodeWProducts.get(prod.ProductCode).get(key).Id) ? 
                            prodCodeWProducts.get(prod.ProductCode).get(key).Id : null : null;
                        
                        Id = keyId == null ? prodCodeWProducts.get(prod.ProductCode).containsKey(uCodePart1) ? 
                            !usedProdId.contains(prodCodeWProducts.get(prod.ProductCode).get(uCodePart1).Id) ? 
                            prodCodeWProducts.get(prod.ProductCode).get(uCodePart1).Id : null : null : keyId;
                        
                        
                        if(Id != null) {
                            prodObj.Id = Id;
                            String uKey = keyId != null ? key : uCodePart1;
                            usedProdId.add(prodCodeWProducts.get(prod.ProductCode).get(uKey).Id);
                        }
                        else {
                            prodObj.Product_Unique_Code__c = uCodePart1;
                            prodObj.Minimum_Quantity__c = String.valueOf(prodAPIRes[i].sku.minimumQuantity);
                            prodObj.Maximum_Quantity_Available__c = String.valueOf(prodAPIRes[i].sku.maximumQuantity);
                            prodObj.Is_Trail__c = prodAPIRes[i].sku.isTrial;
                            prodObj.SKU_ID__c = prodAPIRes[i].skuId;
                            prodObj.ProductCode = prodAPIRes[i].productId;
                            prodObj.Family='software';
                            prodObj.recordtypeid = gsRecordTypeID;
                        }
                        system.debug('key: '+key);
                        if(!prodMapToUpsert.containsKey(key)) {
                            prodMapToUpsert.put(key,prodObj);
                        }
                    }
                }
                else {
                    THROW new CheckProductMsAvaBatchSoftwareException('Request Failed!! Status Code: ' +response.getStatusCode() + 
                                                         'Status: ' + response.getStatus() +
                                                         'Body: ' + response.getBody());
                }
            }
            if(!prodMapToUpsert.isEmpty()) {
                UPSERT prodMapToUpsert.values();
            }
        }
        catch (Exception e) {
            String error = 'Exception: '+e.getMessage()+'<br< Line: '+e.getLineNumber()+'<br> Cause: '+e.getCause()+
                        '<br> Stack trace: '+e.getStackTraceString();
            errorMessages.add(error);
            System.debug(LoggingLevel.Error,'Exception: '+e.getMessage()+' \n Line: '+e.getLineNumber()+'\n Cause: '+e.getCause()+
                        '\n Stack trace: '+e.getStackTraceString());
        }
        
    }
    
    public void finish(Database.BatchableContext bc) {  
        if(!errorMessages.isEmpty()) {
            String mailBody = '<h3>Below are the errors:</h3><br>';
            for(String error : errorMessages) {
                mailBody += '<br>' +error + '<br>';
            }
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {'sourav.thapliyal@girikon.com'};
                mail.setToAddresses(toAddresses);
            mail.setSubject('Error Logs for checkProductMsAvaBatch Batch');
            mail.setHTMLBody(mailBody);
            Messaging.SendEmailResult[] results = Messaging.sendEmail(
                new Messaging.SingleEmailMessage[] { mail });
        }
    }
    
    Private Set<ProductAvaibilitesWrapper.items> deserializeResponse(String response) {
        System.debug('response: '+response);
        Set<ProductAvaibilitesWrapper.items> products = new Set<ProductAvaibilitesWrapper.items>(); 
        ProductAvaibilitesWrapper deserializeResponse = ProductAvaibilitesWrapper.parse(response);
        for(ProductAvaibilitesWrapper.items item : deserializeResponse.items) {
            if(item.terms != null) {
                for(ProductAvaibilitesWrapper.Terms term : item.terms) {
                    ProductAvaibilitesWrapper.items prod = new ProductAvaibilitesWrapper.items();
                    prod = item.clone();
                    List<ProductAvaibilitesWrapper.Terms> termObj = new List<ProductAvaibilitesWrapper.Terms>();
                    termObj.add(term.clone());
                    prod.terms = termObj;
                    products.add(prod);
                }
            }
            else if(item.sku.supportedBillingCycles[0] == 'one_time') {
                ProductAvaibilitesWrapper.items prod = new ProductAvaibilitesWrapper.items();
                prod = item.clone();
                List<ProductAvaibilitesWrapper.Terms> termObj = new List<ProductAvaibilitesWrapper.Terms>();
                ProductAvaibilitesWrapper.Terms term = new ProductAvaibilitesWrapper.Terms();
                term.billingCycle = 'one_time';
                term.duration = 'One Time';
                termObj.add(term);
                prod.terms = termObj;
                products.add(prod);
            }
        }
        return products;
    }
    
    public class CheckProductMsAvaBatchSoftwareException extends Exception {
        
    }
}