global class createCustomerBatch implements Database.Batchable<sObject>,Database.AllowsCallouts,database.stateful{
    public string recordtype = 'Reseller_Account';
	public string access_token;//= getAccesstoken.GetaccessTokenCallout(); 
	
    public list<string> mIdList = new list<string>();	
    public map<string,string> processedId = new map<string,string>();
    public string  gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
    public string  gsRecordTypeContactID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
    public  createCustomerBatch(string accesstoken,List<string> acclist){
        this.access_token = accesstoken;
        system.debug('acclistacclistacclist' + acclist);
		this.mIdList = acclist;
        system.debug('acclist' + this.mIdList);
    }
    	
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        return Database.getQueryLocator([Select ID,Microsoft_ID__c, Name,Domain__c,(select id from contacts limit 1) from Account where Id IN:  this.mIdList]);
    }
    global void execute(Database.BatchableContext BC, List<Account> accountrecords) {
         createAccountContactWrap deserializeResponse = new createAccountContactWrap();
         list<Contact> cList = new list<Contact>();
         map<string,account>aMap = new map<string,account>();
        list<account>aLis= new list<account>();
        for(Account a: accountrecords)
        {
            aMap.put(a.Microsoft_ID__c,a);
        }
        list<account> aList = new list<account>();
        for(string mID : aMap.keyset()){
            system.debug('lllllllllllll' + mID);
            //string access_token = getAccesstoken.GetaccessTokenCallout();
            system.debug('access_token' + access_token);
            string endpoint = MS_Constants.ENDPOINTURL_CUST+ '/'+ mID;
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod(MS_Constants.METHOD_GET);
            request.settimeout(120000);
            request.setHeader('Authorization','Bearer '+access_token); 
            request.setHeader(MS_Constants.CONTENTTYPE, 'contentType');
            HttpResponse response = http.send(request);
            // Parse the JSON response
            if (response.getStatusCode() == 200) {
                System.debug('The status code returned was not expected: ' +
                             response.getStatusCode() + ' ' + response.getStatus() + '' + response.getBody());
                deserializeResponse = createAccountContactWrap.parse(response.getBody());
                system.debug('(setstring)deserializeResponse.get(' + aMap.get(deserializeResponse.companyProfile.tenantId).Domain__c);
                system.debug('test' + deserializeResponse.companyProfile.domain);
                //return null;//(string)deserializeResponse.get('access_token');
                system.debug('aMap.get(deserializeResponse.companyProfile.tenantId).contacts' + aMap.get(deserializeResponse.companyProfile.tenantId).contacts.size());
                if(!processedId.containskey(deserializeResponse.companyProfile.tenantId) && mID == deserializeResponse.companyProfile.tenantId){
                    if(aMap.get(deserializeResponse.companyProfile.tenantId).contacts == null || aMap.get(deserializeResponse.companyProfile.tenantId).contacts.size()==0){
                        Contact c = new contact();
                        c.firstname = deserializeResponse.billingProfile.defaultAddress.firstName ; 
                        c.LastName = deserializeResponse.billingProfile.defaultAddress.lastName;
                        c.Email =  deserializeResponse.billingProfile.email;
                        c.Phone = deserializeResponse.billingProfile.defaultAddress.phoneNumber;
                        c.MailingCity =  deserializeResponse.billingProfile.defaultAddress.city;
                                                 for(Country_Name_With_Country_Code__mdt c1 : [select id ,Country_Name__c,Language__c,label from Country_Name_With_Country_Code__mdt where Label=: deserializeResponse.billingProfile.defaultAddress.country  ]){
                        c.MailingCountry= c1.Country_Name__c ;
                        
                    }
                                              /*  if(Country_Name_With_Country_Code__mdt.getInstance(deserializeResponse.billingProfile.defaultAddress.country) != null){

                        c.MailingCountry = Country_Name_With_Country_Code__mdt.getInstance(deserializeResponse.billingProfile.defaultAddress.country).Country_Name__c ;
                                                }*/
                        c.MailingPostalCode =  deserializeResponse.billingProfile.defaultAddress.postalCode;
                        c.Mailing_State__c = deserializeResponse.billingProfile.defaultAddress.state;
                        c.MailingStreet =  deserializeResponse.billingProfile.defaultAddress.addressLine1;
                        c.AccountId =  aMap.get(deserializeResponse.companyProfile.tenantId).id;
                        c.RecordTypeId = gsRecordTypeContactID ;
                        cList.add(c);
                    }else{
                        Contact c = new contact();
                        c.id=   aMap.get(deserializeResponse.companyProfile.tenantId).contacts[0].id;       
                        c.firstname = deserializeResponse.billingProfile.defaultAddress.firstName ; 
                        c.LastName = deserializeResponse.billingProfile.defaultAddress.lastName;
                        c.Email =  deserializeResponse.billingProfile.email;
                        c.Phone = deserializeResponse.billingProfile.defaultAddress.phoneNumber;
                        c.MailingCity =  deserializeResponse.billingProfile.defaultAddress.city;
                    for(Country_Name_With_Country_Code__mdt c2 : [select id ,Country_Name__c,Language__c,label from Country_Name_With_Country_Code__mdt where Label=: deserializeResponse.billingProfile.defaultAddress.country  ]){
                            c.MailingCountry = c2.Country_Name__c ;
                    }
                       /* if(Country_Name_With_Country_Code__mdt.getInstance(deserializeResponse.billingProfile.defaultAddress.country) != null){
                        c.MailingCountry = Country_Name_With_Country_Code__mdt.getInstance(deserializeResponse.billingProfile.defaultAddress.country).Country_Name__c;// deserializeResponse.billingProfile.defaultAddress.country;
                        }*/
                        c.MailingPostalCode =  deserializeResponse.billingProfile.defaultAddress.postalCode;
                       // c.MailingState = deserializeResponse.billingProfile.defaultAddress.state;
                        c.Mailing_State__c =deserializeResponse.billingProfile.defaultAddress.state;
                        c.MailingStreet =  deserializeResponse.billingProfile.defaultAddress.addressLine1;
                        c.AccountId =  aMap.get(deserializeResponse.companyProfile.tenantId).id;
                        c.RecordTypeId = gsRecordTypeContactID ;
                        
                        cList.add(c);
                    }  
                    AccountTriggerHandler.isFirstTime = false;
                    ContactTriggerHandler.isFirstTime = false;
                    Account a = new account();
                    a.BillingCity =  deserializeResponse.billingProfile.defaultAddress.city;
                                        for(Country_Name_With_Country_Code__mdt c2 : [select id ,Country_Name__c,Language__c,label from Country_Name_With_Country_Code__mdt where Label=: deserializeResponse.billingProfile.defaultAddress.country  ]){
                                         a.BillingCountry = c2.Country_Name__c;
                                        }
                       
                            a.BillingPostalCode =  deserializeResponse.billingProfile.defaultAddress.postalCode;
                    //a.BillingState = deserializeResponse.billingProfile.defaultAddress.state;
                    a.Billing_State__c = deserializeResponse.billingProfile.defaultAddress.state;
                    a.BillingStreet =  deserializeResponse.billingProfile.defaultAddress.addressLine1;
                    a.Name = deserializeResponse.companyProfile.companyName;
                    a.IsTriggerRunning__c =true;
                    a.id= aMap.get(deserializeResponse.companyProfile.tenantId).id;
                    alis.add(a);
                    processedId.put(deserializeResponse.companyProfile.tenantId,aMap.get(deserializeResponse.companyProfile.tenantId).id);
                }
                
            }else {
                System.debug(response.getBody());
                
                // return  response.getbody();
            }
            
        }
        system.debug('deserializeResponse.billingProfile' + deserializeResponse.billingProfile);
        
        system.debug('cListcListcList' + cList);
        if(cList.size()> 0){
            try{
               database.upsert(cList,false);
                //upsert cList;
            }catch(exception ex){
                
            }
        }
        if(alis.size()>0){
            try{
                database.update(alis,false);
            }catch(exception ex){}
        }
    }
    
    global void finish(Database.BatchableContext BC){    
    }
}