/*
Created By          : Girikon (Rakesh)
Created On          : Nov 17, 2023
@description        : This class used to update subscription renewal in microsoft side and in salesforce.
Test Class          : MySubscriptionControllerTest (95%)

Modification log --
Modified By         : Girikon (Rakesh)
Modified On         : Nov 25, 2023
*/
public without sharing class ManageRenewal {

    @AuraEnabled
    public static ReturnWrapper getDetails(string recordId)
    {
        ReturnWrapper rtnObj=new ReturnWrapper();
        Subscription_Line_Item__c subObj=[SELECT Id,Name ,scheduled_Next_Billing_Cycle__c,scheduled_Next_Quantity__c,scheduled_Next_Term_Duration__c,Product__r.ProductCode,Product__c, Quantity__c , Product__r.Supported_Billing_Frequency__c, Product__r.Is_Trail__c,Product__r.Minimum_Quantity__c ,Account__r.BillingCountryCode, Account__r.ParentId , CatalogItemId_AU__c,Auto_Renew__c, CatalogItemId__c, Term_Duration__c , SubscriptionId__c , Status__c , Billing_Frequency__c , Category__c , Billing_Cycle_Start_Date__c, Billing_Cycle_End_Date__c, Account__r.Microsoft_ID__c
                            FROM Subscription_Line_Item__c Where Id =:recordId  limit 1];
        List<Product2> prodList=[Select Id,Name,ProductCode,Term_Duration__c,Billing_Type__c,Supported_Billing_Frequency__c FROM Product2 WHERE ProductCode =:subObj.Product__r.ProductCode];
        List<TermOption> termOptionsList=new List<TermOption>();
        Set<String> setValue=new Set<String>();
        TermOption tObj1=new TermOption();
        tObj1.label='No Change';
        tObj1.value='';
        termOptionsList.add(tObj1);
        for(product2 obj:prodList)
        {
            if(!setValue.contains(obj.Term_Duration__c))
            {
                TermOption tObj=new TermOption();
                if(obj.Term_Duration__c=='P1Y')
                {
                    tObj.label='Annual';
                }
                else if(obj.Term_Duration__c=='P3Y')
                {
                    tObj.label='Triennial';
                }
                else if(obj.Term_Duration__c=='P1M')
                {
                    tObj.label='Monthly';
                }
                else
                {
                    tObj.label=obj.Term_Duration__c;
                }  
                tObj.value=obj.Term_Duration__c;
                termOptionsList.add(tObj);
                setValue.add(obj.Term_Duration__c);
            }
        }      
        rtnObj.obj=subObj;           
        rtnObj.termOptions=termOptionsList;  
        //system.debug('options= '+termOptionsList)   ;
        return rtnObj;
    }

    @AuraEnabled    
    public static List<TermOption> getBillingOption(String term,String supportedBillingFrequency)
    {
        List<TermOption> billingOptions=new List<TermOption>();
        if(term =='P1M')
        {
          List<String> ls2 = new List<String>();
          ls2.add('Monthly');
          billingOptions=makeOption(ls2);
        }
        else if(term =='P1Y')
        {
          string str1=supportedBillingFrequency.replace('Triennial', '');
          List<String> ls2 =str1.split(';');
          billingOptions=makeOption(ls2);
        }
        else if(term =='P3Y')
        {
            string str1=supportedBillingFrequency;
            List<String> ls2 =str1.split(';');
            billingOptions=makeOption(ls2);
        }
        else if(term =='One Time')
        {
            List<String> ls2 = new List<String>();
            ls2.add('one_time');
            billingOptions=makeOption(ls2);
        }
        return billingOptions;
    }
    public static List<TermOption> makeOption(List<String> strList)
    {
        List<TermOption> objList=new List<TermOption>();
        TermOption tObj1=new TermOption();
        tObj1.label='No Change';
        tObj1.value='';
        objList.add(tObj1);
        for(string obj:strList)
        {
            TermOption wObj=new TermOption();
            wObj.label=obj;
            if(obj=='one_time')
            {
               wObj.label='One Time'; 
            }
            wObj.value=obj;
            objList.add(wObj);
        }
        return objList;
    }
    public class TermOption
    {
        @AuraEnabled public string label;
        @AuraEnabled public string value;
    }
    public class ReturnWrapper
    {
        @AuraEnabled public Subscription_Line_Item__c obj;
        @AuraEnabled public List<TermOption> termOptions;
    }

    @AuraEnabled
    public static string updateRenewal(string product,integer quantity,string id,string msCusId,string msSubId,Subscription_Line_Item__c sublObj,Boolean isDelete)
    {
        string returnvalue;
       // system.debug('Test renewal= '+product);
        product wrapperPrd = (product)JSON.deserialize(product, product.class);
        scheduledNextTermInstructions obj=new scheduledNextTermInstructions();
        obj.product=wrapperPrd;
        obj.quantity=quantity;
        finalWrapper fObj=new finalWrapper();
        fObj.id=msSubId;
        if(!isDelete)
        {
            fObj.scheduledNextTermInstructions=obj;
        }
        fObj.autoRenewEnabled=true;
        System.debug('Producet==>'+JSON.serialize(fObj));
        String endpoint = 'https://api.partnercenter.microsoft.com/v1/customers/'+msCusId+'/subscriptions/'+msSubId;
        string access_token = getAccesstoken.GetaccessTokenCallout();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('PATCH');
        request.setTimeout(120000);
        request.setHeader('Authorization','Bearer '+access_token); 
        request.setHeader('Content-Type', 'application/json');
        String requestBody =JSON.serialize(fObj);
        request.setBody(requestBody);
        Http http = new Http();
        try 
        {
            HttpResponse response = http.send(request);
            //System.debug('Response Code in Update Microsoft class==>'+response.getStatusCode());
            if(response.getStatusCode() == 200 || response.getStatusCode() == 202) 
            {
                String responseBody = response.getBody();                
                //System.debug('Response Body:@@ ' + responseBody);
                Database.update(sublObj);
                returnvalue = 'Success';
            } 
            else
            {
                returnvalue ='Subscription scheduled next term instructions are invalid.';
            }
        } 
        catch (System.CalloutException e) 
        {
            //System.debug('Error: ' + e.getMessage());
            //return null;
            returnvalue = e.getMessage();
        }
        return returnvalue;
    }
    public class product
    {
        @AuraEnabled public string productId;
        @AuraEnabled public string skuId;
        @AuraEnabled public string availabilityId;
        @AuraEnabled public string billingCycle;
        @AuraEnabled public string termDuration;
    }
    public class scheduledNextTermInstructions
    {
        @AuraEnabled public product product;
        @AuraEnabled public integer  quantity;
    }
    public class finalWrapper
    {
        @AuraEnabled public String  id;
        @AuraEnabled public scheduledNextTermInstructions  scheduledNextTermInstructions;
        @AuraEnabled public Boolean autoRenewEnabled;
    }
}