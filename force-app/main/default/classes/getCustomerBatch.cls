/*
Created By          : 
Created On          : 
@description        : 
Test Class          : getCustomerBatchTest (84%)

Modification log --
Modified By         : Girikon (Sourav T)
Modified On         : March 20, 2024
@descrption         : This class is used to get all the customer from MPC and create the Account in salesforce  (createNewCustomer).
*/

public class getCustomerBatch implements Database.Batchable<String>,Database.AllowsCallouts,database.stateful {
    public string  mscustomer = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();  
    public string access_token = getAccesstoken.GetaccessTokenCallout();
    public getCustomerWrapper deserializeResponse;
    public string  gsRecordTypeContactID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
    public Map<String,Country_Name_With_Country_Code__mdt> countryCodeMap = new Map<String,Country_Name_With_Country_Code__mdt>();
    
    public Iterable<String> start(Database.BatchableContext bc) {
        for(Country_Name_With_Country_Code__mdt counrtyCode : [select id,Country_Name__c,Label from Country_Name_With_Country_Code__mdt]) {
            countryCodeMap.put(counrtyCode.Label,counrtyCode);
        }
        this.deserializeResponse = getCustomer();
        if(this.deserializeResponse == null) {
            throw new getCustomerBatchException('Got an Error while parsing the response!!');
        }
        Set<String> exisMSIds = new Set<String>();
        List<Account> acc2Insert = new List<Account>();
        for(Account acc : [SELECT ID,Microsoft_ID__c FROM Account WHERE Microsoft_ID__c != null AND RecordTypeID =: mscustomer AND InActive__c = false ORDER BY Microsoft_ID__c]) {
            exisMSIds.add(acc.Microsoft_ID__c);
        }
        System.debug(LoggingLevel.Info,'exisMSIds: '+exisMSIds);
        for(getCustomerWrapper.cls_items customer : this.deserializeResponse.items) {
            if(!exisMSIds.contains(customer.id)) {
                Account newAcc = new Account();
                newAcc.Domain__c =  customer.companyProfile.domain;
                newAcc.Microsoft_ID__c  =  customer.companyProfile.tenantId;
                newAcc.Name = customer.companyProfile.companyName;
                newAcc.RecordTypeId = mscustomer;
                acc2Insert.add(newAcc);
            }
        }
        if(!acc2Insert.isEmpty()) {
            try {
                Database.SaveResult[] result = Database.Insert(acc2Insert,true);
                List<String> insertedIds = new List<String>();
                for(Database.SaveResult res : result) {
                    insertedIds.add(res.getId());
                }
                for(Account acc : [SELECT ID,Microsoft_ID__c FROM Account WHERE Id IN : insertedIds]) {
                    exisMSIds.add(acc.Microsoft_ID__c);
                }
            }
            catch(Exception e) {
                System.debug(LoggingLevel.Error,' Exception: '+e.getMessage()+' \n Line: '+e.getLineNumber()+'\n Cause: '+e.getCause()+
                         '\n Stack trace: '+e.getStackTraceString());
                throw new getCustomerBatchException('Exception in Start Method: '+e);
            }
        }
        return exisMSIds;
    }
    
    public void execute(Database.BatchableContext bc,List<String> exisMSIds) {
        List<Account> accs2Update = [SELECT ID,Microsoft_ID__c, Name,Domain__c,(SELECT id FROM contacts LIMIT 1) FROM Account WHERE Microsoft_ID__c IN: exisMSIds];
        List<Contact> contacts2Upsert = new List<Contact>();
        try {
            for(Account acc : accs2Update) {
                string endpoint = MS_Constants.ENDPOINTURL_CUST+ '/'+ acc.Microsoft_ID__c;
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                request.setEndpoint(endpoint);
                request.setMethod(MS_Constants.METHOD_GET);
                request.settimeout(120000);
                request.setHeader('Authorization','Bearer '+access_token); 
                request.setHeader(MS_Constants.CONTENTTYPE, 'contentType');
                HttpResponse response = http.send(request);
                if (response.getStatusCode() == 200) {
                    System.debug(LoggingLevel.Info,'Response body: '+response.getBody());
                    createAccountContactWrap deserializeResponse = createAccountContactWrap.parse(response.getBody());
                    if(acc.Microsoft_ID__c.equalsIgnoreCase(deserializeResponse.id)) {
                        Contact con = new contact();
                        con.firstname = deserializeResponse.billingProfile.defaultAddress.firstName ; 
                        con.LastName = deserializeResponse.billingProfile.defaultAddress.lastName;
                        con.Email =  deserializeResponse.billingProfile.email;
                        con.Phone = deserializeResponse.billingProfile.defaultAddress.phoneNumber;
                        con.MailingCity =  deserializeResponse.billingProfile.defaultAddress.city;
                        con.MailingCountry = countryCodeMap.get(deserializeResponse.billingProfile.defaultAddress.country).Country_Name__c;
                        con.MailingPostalCode =  deserializeResponse.billingProfile.defaultAddress.postalCode;
                        con.Mailing_State__c = deserializeResponse.billingProfile.defaultAddress.state;
                        con.MailingStreet =  deserializeResponse.billingProfile.defaultAddress.addressLine1;
                        if(!acc.contacts.isEmpty()) {
                            con.id = acc.contacts[0].id;
                        }
                        con.AccountId =  acc.id;
                        con.RecordTypeId = gsRecordTypeContactID ;
                        contacts2Upsert.add(con);
                        
                        /*AccountTriggerHandler.isFirstTime = false;
						ContactTriggerHandler.isFirstTime = false;*/
                        
                        acc.BillingPostalCode =  deserializeResponse.billingProfile.defaultAddress.postalCode;
                        acc.Billing_State__c = deserializeResponse.billingProfile.defaultAddress.state;
                        acc.BillingStreet =  deserializeResponse.billingProfile.defaultAddress.addressLine1;
                        acc.Name = deserializeResponse.companyProfile.companyName;
                        acc.BillingCountry = countryCodeMap.get(deserializeResponse.billingProfile.defaultAddress.country).Country_Name__c;
                        acc.BillingCity = deserializeResponse.billingProfile.defaultAddress.city;
                        acc.IsTriggerRunning__c =true;
                    }
                }
                else {
                    if(response.getStatusCode() == 404) {
                        acc.InActive__c = true;
                    } 
                    else {
                        throw new getCustomerBatchException('Request Failed!! Status Code: ' +response.getStatusCode() + 
                                                        'Status: ' + response.getStatus() +
                                                        'Body: ' + response.getBody());
                    }
                }
            }
            if(!contacts2Upsert.isEmpty()) {
                UPSERT contacts2Upsert; 
            }
            if(!accs2Update.isEmpty()) {
                UPDATE accs2Update;
            }
        }
        catch(Exception e) {
            System.debug(LoggingLevel.Error,' Exception: '+e.getMessage()+' \n Line: '+e.getLineNumber()+'\n Cause: '+e.getCause()+
                         '\n Stack trace: '+e.getStackTraceString());
            throw new getCustomerBatchException('Exception in Batch Execute method: '+e);
        }
        
    }
    
    public void finish(Database.batchableContext bc) {
        
    }
    
    private getCustomerWrapper getCustomer() {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(MS_Constants.ENDPOINTURL_CUST);
        request.setMethod(MS_Constants.METHOD_GET);
        request.setHeader('Authorization','Bearer '+this.access_token); 
        request.setHeader(MS_Constants.CONTENTTYPE, 'contentType');
        request.setTimeout(120000);
        HttpResponse response = http.send(request);
        getCustomerWrapper deserializeResponse = new getCustomerWrapper();
        try {
            if(response.getStatusCode() == 200) {
                System.debug(LoggingLevel.Info,'Response body: '+response.getBody());
                deserializeResponse = getCustomerWrapper.parse(response.getBody());
            }
            else {
                throw new getCustomerBatchException('Request Failed!! Status Code: ' +response.getStatusCode() + 
                                                    'Status: ' + response.getStatus() +
                                                    'Body: ' + response.getBody());
            }
        }
        catch(Exception e) {
            System.debug(LoggingLevel.Error,' Exception: '+e.getMessage()+' \n Line: '+e.getLineNumber()+'\n Cause: '+e.getCause()+
                         '\n Stack trace: '+e.getStackTraceString());
            throw new getCustomerBatchException('Exception in getCustomerWrapper: '+e);
        }
        return deserializeResponse;
    }
    
    public class getCustomerBatchException extends Exception {
        
    }
}