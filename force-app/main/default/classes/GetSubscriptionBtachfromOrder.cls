/*
Created By          : 
Created On          : 
@description        : 
Test Class          : GetSubscriptionBtachfromOrderTest (85%)

Modification log --
Modified By         : Girikon (Sourav T)
Modified On         : March 20, 2024
@descrption         : This class is used to get the subscription from mpc and update subscription line item */
public class GetSubscriptionBtachfromOrder implements Database.Batchable<sObject>,Database.AllowsCallouts,database.stateful {
    public string  gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();
    public string access_token;
    public Map<String, List<Map<String,PricebookEntry>>> mapUnitprice = new Map<String, List<Map<String,PricebookEntry>>>();
    public Map<String,String> errorMessages = new Map<String,String>();
    
    public  GetSubscriptionBtachfromOrder(string accesstoken){
        this.access_token = accesstoken;
    }
    
    public List<Subscription_Line_Item__c> start(Database.BatchableContext bc) {
        
        List<Subscription_Line_Item__c> exSubLineItems = [select id,Account__c,Account__r.ParentId,SubscriptionId__c,Subscription__r.Microsoft_ID__c,Billing_Cycle_Start_Date__c,status__c 
                                                          from Subscription_Line_Item__c 
                                                          where Subscription__r.Microsoft_ID__c != null AND status__c != 'Deleted'];
        
        Set<Id> accountIds = new Set<Id>();
        for(Subscription_Line_Item__c lineItems : exSubLineItems) {
            accountIds.add(lineItems.Account__r.ParentId);
        }
        
        for(PricebookEntry productEntry :[Select id, Addon_Unit_Price__c, Product2Id, Product2.Term_Duration__c, Product2.Billing_Type__c, Product2.CatalogItemId__c, Product2.CatalogItemId_AU__c,Product2.SKU_ID__c, Product2.ProductCode, Pricebook2.name, Pricebook2.Account__c, Pricebook2.Account__r.name,Product2.Product_Unique_Code_With_Duration__c,Product2.Family,product2.Segment__c 
                                          From PricebookEntry 
                                          Where (Pricebook2.Name != 'Master ERP PriceBook' and  Pricebook2.Name != 'Master Unit PriceBook' and Pricebook2.Name !='Standard Price Book') 
                                          and IsActive = true and Pricebook2.Account__c IN: accountIds]) 
        {
            if(productEntry.Product2.Product_Unique_Code_With_Duration__c != null) {
                String key = productEntry.product2.Product_Unique_Code_With_Duration__c.toUpperCase();
                List<Map<String,PricebookEntry>> pbeListOfMap = new List<Map<String,PricebookEntry>>();
                if(mapUnitprice.containsKey(productEntry.Pricebook2.Account__c)) {
                    pbeListOfMap = mapUnitprice.get(productEntry.Pricebook2.Account__c);
                }
                Map<String,PricebookEntry> newPBEMap = new Map<String,PricebookEntry>();
                newPBEMap.put(key, productEntry);
                if(!pbeListOfMap.contains(newPBEMap)) {
                    pbeListOfMap.add(newPBEMap);
                }
                mapUnitprice.put(productEntry.Pricebook2.Account__c, pbeListOfMap);
            }
        }
        return exSubLineItems;
    }
    
    public void execute(Database.BatchableContext bc, List<Subscription_Line_Item__c> subLineItems) {
        String errorKey;
        try{ 
            for(Subscription_Line_Item__c subLineItem : subLineItems){
                errorKey = 'Customer MS Id: ' + subLineItem.Subscription__r.Microsoft_ID__c + 
                                      ' Subscription MS Id: '+ subLineItem.SubscriptionId__c;
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                request.setEndpoint('https://api.partnercenter.microsoft.com/v1/customers/'+ subLineItem.Subscription__r.Microsoft_ID__c+'/subscriptions/'+ subLineItem.SubscriptionId__c);
                request.setMethod('GET');
                request.settimeout(120000);
                request.setHeader('Authorization','Bearer '+access_token); 
                request.setHeader('Content-Type', 'contentType');
                HttpResponse response = http.send(request);
                if (response.getStatusCode() == 200) {
                    SubscriptionWrapperWithOrder lineItemDetails = SubscriptionWrapperWithOrder.parse(response.getBody());
                    subLineItem.Status__c = lineItemDetails.status.capitalize();
                    sublineItem.Billing_Frequency__c = String.isBlank(lineItemDetails.billingCycle) || lineItemDetails.billingCycle == 'none' ? 'none' : lineItemDetails.billingCycle.capitalize();
                    if(lineItemDetails.scheduledNextTermInstructions != null ) {
                        subLineItem.scheduled_Next_End_Date__c  = lineItemDetails.scheduledNextTermInstructions.customTermEndDate != null ? date.valueof(lineItemDetails.scheduledNextTermInstructions.customTermEndDate) : null;
                        subLineItem.scheduled_Next_Quantity__c = lineItemDetails.scheduledNextTermInstructions.quantity != null ? lineItemDetails.scheduledNextTermInstructions.quantity :null;
                        subLineItem.scheduled_Next_Billing_Cycle__c = lineItemDetails.scheduledNextTermInstructions.product.billingCycle != null ? lineItemDetails.scheduledNextTermInstructions.product.billingCycle : null;
                        subLineItem.scheduled_Next_Term_Duration__c = lineItemDetails.scheduledNextTermInstructions.product.termDuration != null ? lineItemDetails.scheduledNextTermInstructions.product.termDuration : null;
                    }
                    subLineItem.Is_Trail__c = lineItemDetails.isTrial;
                    subLineItem.Auto_Renew__c = lineItemDetails.autoRenewEnabled;
                    subLineItem.SubscriptionId__c = lineItemDetails.id;
                    subLineItem.Quantity__c  = lineItemDetails.quantity;
                    subLineItem.Actual_Start_Date__c = lineItemDetails.creationDate != null ? date.valueof(lineItemDetails.creationDate) : null;
                    
                    if(lineItemDetails.commitmentEndDateTime != null ) {
                        subLineItem.Billing_Cycle_End_Date__c = date.valueof(lineItemDetails.commitmentEndDateTime);
                    }
                    else if(lineItemDetails.commitmentEndDate != null) {
                        list<String> lstSplitDate = lineItemDetails.commitmentEndDate.split('T')[0].split('-');
                        Date myDate = date.newinstance(Integer.valueOf(2119), Integer.valueOf(lstSplitDate[1]), Integer.valueOf(lstSplitDate[2]));
                        subLineItem.Billing_Cycle_End_Date__c = myDate;
                    }
                    
                    if(lineItemDetails.billingCycleEndDate != null && lineItemDetails.autoRenewEnabled && 
                       (date.valueof(lineItemDetails.billingCycleEndDate) == system.today() 
                        || date.valueof(lineItemDetails.billingCycleEndDate) == system.today().adddays(-1))) {
                            subLineItem.Billing_Cycle_Start_Date__c    = system.today();
                        }
                    else if(lineItemDetails.effectiveStartDate != null && 
                            subLineItem.Billing_Cycle_Start_Date__c == null) {
                                subLineItem.Billing_Cycle_Start_Date__c = date.valueof(lineItemDetails.effectiveStartDate);  
                            }
                    
                    subLineItem.Term_Duration__c = lineItemDetails.billingCycle == 'one_time' 
                        && ( String.isEmpty(lineItemDetails.termDuration) || lineItemDetails.termDuration == 'none') ? 'One Time' : lineItemDetails.termDuration;
                    
                    subLineItem.CatalogItemId__c = lineItemDetails.offerId;
                    
                    Map<String,String> productDetails = getProdDetails(lineItemDetails.links.availability.uri,lineItemDetails.offerId);
                    String keyToMatch = (productDetails.get('productId') + ':' + productDetails.get('skuId') + ':' + lineItemDetails.billingCycle + ':'
                                         + subLineItem.Term_Duration__c + ':' + productDetails.get('segment')).toUpperCase();  
                    
                    if(mapUnitprice.containsKey(subLineItem.Account__r.ParentId)) {
                        for(Map<String,PricebookEntry> item : mapUnitprice.get(subLineItem.Account__r.ParentId)) {
                            if(item.containsKey(keyToMatch))
                            {
                                subLineItem.Product__c = item.get(keyToMatch).Product2Id ;
                                subLineItem.Unit_Price__c = item.get(keyToMatch).Addon_Unit_Price__c; 
                                subLineItem.Total_Price__c = lineItemDetails.quantity * item.get(keyToMatch).Addon_Unit_Price__c;
                                break;
                            }
                        }
                    }
                    
                    if(lineItemDetails.productType != null) {
                        subLineItem.Category__c = lineItemDetails.productType.id == 'OnlineServicesNCE' ? 'OnlineService' : 'Software';
                    }
                    subLineItem.friendlyName__c = String.isNotBlank(lineItemDetails.friendlyName) ? lineItemDetails.friendlyName : '' ;
                }
                else {
                    errorMessages.put('Customer MS Id: ' + subLineItem.Subscription__r.Microsoft_ID__c + 
                                      ' Subscription MS Id: '+ subLineItem.SubscriptionId__c,' Response:<ol><li>Status code: '+response.getStatusCode()
                                      +'</li><li>Status: ' +response.getStatus()
                                      + '</li><li>Body: ' +response.getBody()+'</li>');
                }
            }
            UPDATE subLineItems; 
        }
        catch(DmlException e) {
            String error = 'Exception: '+e.getMessage()+' \n Line: '+e.getLineNumber()+'\n Cause: '+e.getCause()+
                         '\n Stack trace: '+e.getStackTraceString();
                errorMessages.put('UPDATE DML Errors: ',error);
        }
        catch(exception e) { 
            String error;
            if(e.getMessage() == 'Read timed out') {
                errorMessages.put(errorKey,'Read Time Out Error.');
            }
            else {
                errorMessages.put(errorKey,'Exception: '+e.getMessage()+' \n Line: '+e.getLineNumber()+'\n Cause: '+e.getCause()+
                         '\n Stack trace: '+e.getStackTraceString());
            }
        }
    }
    
    public void finish(Database.BatchableContext bc) {
        List<String> listOfEmailAddresses = new List<String>();
            for(Apex_class_setting__c setting : [SELECT Id,csvIndex__c,Name,Email__c FROM Apex_class_setting__c WHERE Email__c != null]) {
                listOfEmailAddresses.add(setting.Email__c);
            }
        if(!errorMessages.isEmpty()) {
            String mailBody = '<h3>Below are the errors:</h3><br>';
            for(String key : errorMessages.keySet()) {
                mailBody += key + errorMessages.get(key) + '<br>';
            }
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(listOfEmailAddresses);
            mail.setSubject('Error Logs for GetSubscriptionBtachfromOrder Batch');
            mail.setHTMLBody(mailBody);
            Messaging.SendEmailResult[] results = Messaging.sendEmail(
                new Messaging.SingleEmailMessage[] { mail });
            
        }
    }
    public Map<String,String> getProdDetails(String prodAvailabilityUri,String offerId)
    {
        if(String.isBlank(prodAvailabilityUri) || String.isBlank(offerId)){return null;}
        system.debug(loggingLevel.Info,'product availability url: '+prodAvailabilityUri);
        String endpoint ='https://api.partnercenter.microsoft.com/v1'+prodAvailabilityUri;
        system.debug(loggingLevel.Info,'endpoint: ' + endpoint);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('GET');
        request.setHeader('Authorization','Bearer '+access_token); 
        request.setHeader('Content-Type', 'contentType');
        request.settimeout(120000);
        HttpResponse response = http.send(request);
        Map<String,String> productDetails = new Map<String,String>();
        // Parse the JSON response
        if (response.getStatusCode() != 201) {
            System.debug(LoggingLevel.Info,'response code: ' +
                         response.getStatusCode() + ' \n STATUS: ' + response.getStatus() + ' \n BODY: ' + response.getBody());
            ProductAvaibilitesWrapper.Items deserializeResponse = (ProductAvaibilitesWrapper.Items)JSON.deserialize(response.getBody(),ProductAvaibilitesWrapper.Items.class);
            system.debug('deserializeResponse in getprodDetails: '+deserializeResponse);
            if(deserializeResponse != null){
                system.debug('msProduct.catalogItemId: '+deserializeResponse.catalogItemId);
                system.debug('offerId in getprodDetails: '+offerId);
                if(deserializeResponse.catalogItemId == offerId)
                {
                    productDetails.put('productId',deserializeResponse.productId);
                    productDetails.put('skuId',deserializeResponse.skuId);
                    productDetails.put('segment',deserializeResponse.segment);
                }
            }
        }
        return productDetails.isEmpty() ? null : productDetails;
    }
    
}