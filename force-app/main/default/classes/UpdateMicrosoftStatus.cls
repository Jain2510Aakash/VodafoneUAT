/*
Created By          : Girikon (Mohd Sahil)
Created On          : Oct 28, 2023
@description        : This class used to update subscription line item status in microsoft side and in salesforce.
Test Class          : MySubscriptionControllerTest (85%)

Modification log --
Modified By         : 
Modified On         : 
@description        : 
*/
public without sharing class UpdateMicrosoftStatus {
    // @Future(callout = true)
    public static HttpResponse updateStatus(ManageSubsWrapper subsLineItem)
    {
        
        System.debug('data==>'+subsLineItem);
        String query;
        String msCustomerId = subsLineItem.microsoftId;//'3315f414-b865-4221-8352-b4151e6edd36'; //lineItem[0].Account__r.Microsoft_ID__c;
        String msSubscriptionId =subsLineItem.subscritptionId; //'983d99db-964d-44d0-c0e7-a8ac1d66aa52';//lineItem[0].SubscriptionId__c;
        String endpoint = 'https://api.partnercenter.microsoft.com/v1/customers/'+msCustomerId+'/subscriptions/'+msSubscriptionId;
        string access_token = getAccesstoken.GetaccessTokenCallout();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('PATCH');
        request.setTimeout(120000);
        request.setHeader('Authorization','Bearer '+access_token); 
        request.setHeader('Content-Type', 'application/json');
        String requestBody = '{"Id":\"'+msSubscriptionId+'\",';
        if(subsLineItem.termDuration == 'one_time' || subsLineItem.billingFrq == 'one_time'){
            requestBody += '"Status":\"'+subsLineItem.status + '\",';
            requestBody += '"AutoRenewEnabled":\"'+subsLineItem.autoRenew  + '\"}';
        }else{
            requestBody +='"FriendlyName":\"'+ subsLineItem.friendlyName + '\",';
            requestBody += '"Quantity":'+subsLineItem.quantity + ',';
            requestBody += '"Status":\"'+subsLineItem.status + '\",';
            requestBody += '"AutoRenewEnabled":\"'+subsLineItem.autoRenew + '\",';
            requestBody += '"TermDuration":\"'+subsLineItem.termDuration + '\",';
        }
        
        system.debug('requestBodyrequestBodyrequestBody' + requestBody);
        system.debug('subsLineItem.catalogeId' + subsLineItem.catalogeId);
        if(subsLineItem.catalogeId != Null && (subsLineItem.autoRenew && subsLineItem.scheduleNextBilling != Null && subsLineItem.scheduleNextQuantity != NUll && subsLineItem.scheduleNextTerm != Null))
        {
            String[] code     = subsLineItem.catalogeId.split(':');
            System.debug('Code==>'+code);
            ScheduledNextTermInstructions scheduledNextTermInstructions = new ScheduledNextTermInstructions();
            Product product = new Product();
            product.productId = code[0];
            product.skuId = code[1];
            product.availabilityId = code[2];
            product.billingCycle = subsLineItem.scheduleNextBilling;
            product.termDuration = subsLineItem.scheduleNextTerm;
            
            scheduledNextTermInstructions.quantity = subsLineItem.scheduleNextQuantity;
            scheduledNextTermInstructions.product = product;                    
            requestBody+=  '"scheduledNextTermInstructions":'+Json.serialize(scheduledNextTermInstructions) + ',';
            System.debug('AU==>'+requestBody);
        }
        
        if(subsLineItem.billingFrq == 'Monthly')
        {
            requestBody += '"BillingType":\"'+ 1 + '\"}';
        }
        else if(subsLineItem.billingFrq == 'Annual')
        {
            requestBody += '"BillingType":\"'+ 2 + '\"}';
        }
        /*  else if(subsLineItem.billingFrq == 'one_time')
{
requestBody += '"BillingType":\"'+ 4 + '\"}';
}*/
        else if(subsLineItem.billingFrq == 'Triennial')
        {
            requestBody += '"BillingType":\"'+ 5 + '\"}';
        }
        
        
        // if(!priceBook.isEmpty())
        // {
        
        
        System.debug('request Body==>'+requestBody);     
        request.setBody(requestBody);
        Http http = new Http();
        try {
            HttpResponse response = http.send(request);
            System.debug('Response Code in Update Microsoft class==>'+response.getStatusCode());
            if (response.getStatusCode() == 200 || response.getStatusCode() == 202) {
                String responseBody = response.getBody();
                // CartResponseWarpper cartRes= CartResponseWarpper.parse(responseBody);
                //System.debug('cartRes@@8383: ' + cartRes);
                Subscription_Line_Item__c sub = new Subscription_Line_Item__c();
                sub.id = subsLineItem.id;
                if(subsLineItem.name.length() >0 && subsLineItem.name.length() <= 80)
                {
                    sub.Name = subsLineItem.name.substring(0, subsLineItem.name.length());
                }
                if(subsLineItem.name.length() > 80)
                {
                    sub.Name = subsLineItem.name.substring(0, 80);
                    sub.Subscription_Name_2__c =subsLineItem.name.substring(81, subsLineItem.name.length());
                }
                sub.Auto_Renew__c = subsLineItem.status == 'Suspended' || subsLineItem.status == 'Deleted' ? false : subsLineItem.autoRenew;
                if(!sub.Auto_Renew__c)
                {
                    sub.scheduled_Next_Billing_Cycle__c = '';
                    sub.scheduled_Next_Quantity__c = 0;
                    sub.scheduled_Next_Term_Duration__c = '';
                }
                sub.Status__c = subsLineItem.status;
                sub.Quantity__c = subsLineItem.quantity;
                sub.Total_Price__c = subsLineItem.unitPrice * subsLineItem.quantity;
                sub.Billing_Frequency__c = subsLineItem.billingFrq;
                sub.Term_Duration__c = subsLineItem.termDuration;
                
                Database.update(sub);
                System.debug('Response Body:@@ ' + responseBody);
            } 
            else
            {
                System.debug('Error Response: ' + response.getBody());
            }
            return response;
        } catch (System.CalloutException e) {
            System.debug('Error: ' + e.getMessage());
            return null;
        }
        // }
        //return null;
    }
    
    public class ScheduledNextTermInstructions
    {  
        @AuraEnabled public decimal quantity;
        @AuraEnabled public Product product;
    }
    
    public class Product
    {
        @AuraEnabled public string productId;
        @AuraEnabled public string skuId;
        @AuraEnabled public string availabilityId;
        @AuraEnabled public string billingCycle;
        @AuraEnabled public string termDuration;
    }
}