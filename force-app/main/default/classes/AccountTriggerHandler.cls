public class AccountTriggerHandler {
    public static Boolean isFirstTime = true;
    //public string recordtype = 'Reseller_Account';
    public static string  gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
    public static void insertAccountWithAutoString(map<id,Account> accList) {
        String myString = 'onmicrosoft.com';

        List<Account> accListRec =new List<Account>();
          for(Account acc: [select id,Domain_Name__c,Domain__c,recordtypeid from account where id IN: accList.keyset()]){
            if(acc.RecordTypeId == gsRecordTypeID && acc.Domain__c == null ){
           account a = new account();
                a.id= acc.id;
                if(!test.isrunningtest()){
            a.Domain__c = acc.Domain_Name__c +'.'+ myString;
                }
           accListRec.add(a);
            }
        }
       
        if(!accListRec.isEmpty() ){
            update accListRec;
        }
    }
     
    public static void updateCompanyName(map<id,Account> oldaccMap,map<id,Account>newaccMap){
        string companyName; 
        string msid;
        if(newaccMap.size()>0){
           for(Account ac:  newaccMap.values()){
               
               if( ac.Name !=  oldaccMap.get(ac.Id).Name && isFirstTime == true){
                   msid= ac.Microsoft_ID__c;
                   companyName  = ac.id;  
               }
        }
    }
        if(msid != null && msid != '' && companyName!= null && companyName !=''){
        updateCustomer(msid,companyName);
        }
    }
 @future(callout = true)
    public static void updateCustomer(string mID,string companyName) {
     account ac= [select id,Name ,(select id , email,MailingAddress, firstname,lastname,mobilephone,MailingCity,MailingPostalCode,MailingStreet,MailingCountry,MailingState,Mailing_State__c from Contacts limit 1) from account where id=: companyName ]; 
       
            String endpoint = MS_Constants.ENDPOINTURL_CUST +'/'+ mID ;
            string access_token = getAccesstoken.GetaccessTokenCallout();
            system.debug('access_token' + access_token);
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod(MS_Constants.METHOD_GET);
            request.setHeader('Authorization','Bearer '+access_token); 
            request.setHeader(MS_Constants.CONTENTTYPE, 'contentType');
            HttpResponse response = http.send(request);
            // Parse the JSON response
            if (response.getStatusCode() != 201) {
                getCustomerEtagWrap deserializeResponse = getCustomerEtagWrap.parse(response.getBody());
                if(deserializeResponse.id == mID){
                        System.debug('The status code returned was not expected: ' +
                                     response.getStatusCode() + ' ' + response.getStatus() + '' + response.getBody());
                        //,getCustomerWrapper.parse.class);
                       
                        UpdateBillingWrapper fromJSONInstance = new UpdateBillingWrapper();
                        fromJSONInstance.Id = deserializeResponse.BillingProfile.id;
                        fromJSONInstance.FirstName = ac.contacts[0].FirstName ;
                        fromJSONInstance.LastName =ac.contacts[0].LastName;
                        fromJSONInstance.Email =ac.contacts[0].Email ;
                        
                        
                        //fromJSONInstance.country = 'AU'
                    for(Country_Name_With_Country_Code__mdt c : [select id ,Country_Name__c,Language__c from Country_Name_With_Country_Code__mdt where Country_Name__c=: ac.contacts[0].MailingCountry  ]){
                        if( c.Country_Name__c == ac.contacts[0].MailingCountry  ){
                            fromJSONInstance.culture = c.Language__c;
                        }
                    }
                        //fromJSONInstance.culture = Country_Name_With_Country_Code__mdt.getInstance(ac.contacts[0].MailingCountry).Language__c;
                        fromJSONInstance.Language = 'en';
                        fromJSONInstance.CompanyName = ac.Name;
                        
                        UpdateBillingWrapper.ClsDefaultAddress defaultAddress = new UpdateBillingWrapper.ClsDefaultAddress();
                     for(Country_Name_With_Country_Code__mdt c : [select id ,Country_Name__c,Language__c,label from Country_Name_With_Country_Code__mdt where Country_Name__c=: ac.contacts[0].MailingCountry  ]){
                        if( c.Country_Name__c == ac.contacts[0].MailingCountry  ){
                           defaultAddress.country = c.label;
                        }
                    }    
                   // defaultAddress.country = Country_Name_With_Country_Code__mdt.getInstance(ac.contacts[0].MailingCountry).Label;
                        defaultAddress.City =ac.contacts[0].MailingCity;
                    if(ac.contacts[0].MailingState !=  null){
                        defaultAddress.State =ac.contacts[0].MailingState ;
                    } else{
                        defaultAddress.State =ac.contacts[0].Mailing_State__c;	
                    }
                        defaultAddress.Region = ac.contacts[0].MailingStreet ;
                        defaultAddress.AddressLine1 = ac.contacts[0].MailingStreet;
                        defaultAddress.PostalCode = ac.contacts[0].MailingPostalCode;
                        defaultAddress.FirstName =ac.contacts[0].FirstName ;
                        defaultAddress.LastName = ac.contacts[0].LastName;
                        defaultAddress.PhoneNumber = ac.contacts[0].MobilePhone;
                        
                        fromJSONInstance.DefaultAddress = defaultAddress;
                        
                        UpdateBillingWrapper.ClsAttributes attributes = new UpdateBillingWrapper.ClsAttributes();
                        attributes.Etag = deserializeResponse.BillingProfile.attributes.etag;
                        attributes.ObjectType = 'CustomerBillingProfile';
                        fromJSONInstance.Attributes = attributes;
                        String jsonString = JSON.serialize(fromJSONInstance);
                        
                        Http http1 = new Http();
                        HttpRequest request1 = new HttpRequest();
                        request1.setEndpoint(MS_Constants.ENDPOINTURL_CUST+'/'+mID+'/profiles/billing');
                        request1.setMethod('PUT');
                        request1.setbody(jsonString);            
                        request1.setHeader('Authorization','Bearer '+access_token); 
                        request1.setHeader('Content-Type', 'application/json');
                        HttpResponse response1 = http.send(request1);
                        // Parse the JSON response
                        if (response1.getStatusCode() == 200) {
                           /* contact co =  new contact();
                            co.MS_Sync_Status__c = 'MS Sync Completed';
                            co.Id= c.Id;
                            clist.add(co);*/
                            system.debug('jsonString'+jsonString);
                        }else{
                            system.debug('response1response1' + response1.getbody()  );
                        }
                    }
                }
            
        
        /*if(!clist.isempty()){
            update clist;
        }*/
    }
    //return jsonString;
    

    public static void updateResellerPBEntries(Map<Id,Account> mapAccount,Map<Id,Account> mapoldAccount){
        List<PricebookEntry> lstUpdatePBEntry = new List<PricebookEntry> ();
        Map<Id,Account> mapSwAccount = new Map<Id,Account> ();
        string  gsRecordTypeID = Schema.getGlobalDescribe().get('PriceBook2').getDescribe().getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
        
        for(Account objAcc: mapAccount.values()){
            if(objAcc.Software_Discount__c != mapoldAccount.get(objAcc.Id).Software_Discount__c || 
            objAcc.Service_Discount__c != mapoldAccount.get(objAcc.Id).Service_Discount__c){
                mapSwAccount.put(objAcc.Id, objAcc);
            }                       
        }
        system.debug('========mapSwAccount====='+mapSwAccount.size()+'=='+mapSwAccount);
        if(!mapSwAccount.isEmpty()){
            for(PricebookEntry objExistingPBN :[Select Id, name, Product_Family__c,UnitPrice, Product2Id, Pricebook2Id, Pricebook2.Account__c, Product2.ERP_Price__c 
                                                From PricebookEntry
                                                Where Pricebook2.Account__c =: mapSwAccount.keyset() and IsActive = true]){
                system.debug('========objExistingPBN====='+objExistingPBN);
                system.debug('========apSwAccount.containsKey====='+mapSwAccount.containsKey(objExistingPBN.Pricebook2.Account__c));                                    
                system.debug('========apSwAccount.containsKey====='+objExistingPBN.Product2.ERP_Price__c);
                system.debug('========apSwAccount.containsKey====='+mapSwAccount.get(objExistingPBN.Pricebook2.Account__c).Software_Discount__c); 
                                              
                if(objExistingPBN.Product_Family__c == MS_Constants.FAMILY_SOFTWARE){
                    PricebookEntry objsoftware = new PricebookEntry();
                    objsoftware.Id = objExistingPBN.Id;
                    if(mapSwAccount.containsKey(objExistingPBN.Pricebook2.Account__c) && 
                        objExistingPBN.Product2.ERP_Price__c != null &&
                       mapSwAccount.get(objExistingPBN.Pricebook2.Account__c).Software_Discount__c != null){
                        objsoftware.UnitPrice = objExistingPBN.Product2.ERP_Price__c - (objExistingPBN.Product2.ERP_Price__c * mapSwAccount.get(objExistingPBN.Pricebook2.Account__c).Software_Discount__c/100);
                    }//if
                    lstUpdatePBEntry.add(objsoftware);                 
                }
                if(objExistingPBN.Product_Family__c == MS_Constants.FAMILY_ONLINESERVICE){
                    PricebookEntry objservice = new PricebookEntry();
                    objservice.Id = objExistingPBN.Id;
                    if(mapSwAccount.containskey(objExistingPBN.Pricebook2.Account__c) &&
                    objExistingPBN.Product2.ERP_Price__c != null &&
                    mapSwAccount.get(objExistingPBN.Pricebook2.Account__c).Service_Discount__c != null){
                        objservice.UnitPrice = objExistingPBN.Product2.ERP_Price__c - (objExistingPBN.Product2.ERP_Price__c * mapSwAccount.get(objExistingPBN.Pricebook2.Account__c).Service_Discount__c/100);
                    }//if
                    lstUpdatePBEntry.add(objservice);                   
                }
            }//for
            system.debug('========lstUpdatePBEntry========'+lstUpdatePBEntry.size()+'=='+lstUpdatePBEntry);
            if(!lstUpdatePBEntry.isEmpty()){
               update lstUpdatePBEntry;
            }
            
        }//if       
    }
    
    public static void UpdateOwner(map<id,account>oldMap, map<id,account>newMap){
        map<string,Account> parentIdMap = new map<string,Account>();
        list<string>alist = new list<string>();
        for(Account ac :[select id,parentId,ownerid from account where id IN:newMap.keyset() and parentId != null]){
              if(oldMap.get(ac.id).parentId != ac.ParentId ){  
            	parentIdMap.put(ac.Id,ac);
                  alist.add(ac.ParentId);
            }
        }
        list<account> aLis = new list<account>();
        if(parentIdMap.size()>0){
            for(user u : [select id,AccountId from user where AccountId IN : alist order by createddate ASC limit 1]){
                for(Account acc :  parentIdMap.values()){
                    if(parentIdMap.get(acc.Id).parentId == u.AccountId){
                    account a =  new account();
                    a.OwnerId =  u.id;
                    a.id= acc.Id;
                    aLis.add(a);
                }
            }
        }
        }
        if(aLis.size()>0){
            update aLis;
        }
    }
}