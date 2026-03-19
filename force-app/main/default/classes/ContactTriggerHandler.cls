public  class  ContactTriggerHandler {
    public static Boolean isFirstTime = true;
    public static string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
   public static string  gsaccRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
    public static  void  updateSyncStatusMS(List<Contact> conList){
        for(Contact con:conList){
            if( con.RecordTypeId == gsRecordTypeID ){
                con.MS_Sync_Status__c = 'MS Sync In Progress';
            }
        } 
    }
    public static  void  onAfterInsert(List<Contact> conList){
        string accRecId;
        set<ID> accId=new  set<ID>();
        for(Contact con:conList){
            if(con.recordtypeid == gsRecordTypeID){
                 accId.add(con.accountId);
            }
           
            accRecId= con.accountId;
        }
        Map<Id,Account> accMap=new Map<Id,Account>([SELECT Id,Name,Domain__c,recordtypeid,parentid FROM Account WHERE Id In:accId]);
        /*user sharing*/
          map<string,AccountShare> sListMap = new map<string,AccountShare>();
          map<string,AccountShare>asMap = new map<string,AccountShare>();
        if( accId.size()>0){
        list<string> aParentList = new list<string>();
        for(Account acc: [select id ,parentid from account where id IN: accId ]){
            aParentList.add(acc.parentid);
        }
                map<string,string>aUserAccMap = new map<string,string>();
        
        for(user u :[select id,AccountId from user where accountid IN: aParentList and isactive = true ]){
            aUserAccMap.put(u.id,u.AccountId);
        }
        for(AccountShare a: [select id,UserOrGroupId,AccountId,AccountAccessLevel from AccountShare]){
            asMap.put(a.AccountId,a);
        }
        system.debug('testtest' + aUserAccMap);
        system.debug('asMap' + asMap);
       
   for(account a :[select id,parentid from account where parentid IN: aUserAccMap.values() and parentid != null ]){
        for(string uid : aUserAccMap.keyset()){
       system.debug('asMap.containskey(a.Id)asMap.containskey(a.Id)' + asMap.containskey(a.Id));
       system.debug('asMap.get(a.Id).UserOrGroupId' + asMap.get(a.Id).UserOrGroupId);
       system.debug('aUserAccMap.get(a.parentid)aUserAccMap.get(a.parentid)' +uid);
       system.debug('asMap.get(a.Id).AccountAccessLevel' + asMap.get(a.Id).AccountAccessLevel);
       if( (!asMap.containskey(a.Id) && asMap.get(a.Id).UserOrGroupId == uid) || (asMap.containskey(a.Id) && asMap.get(a.Id).UserOrGroupId != uid ) )   {
           
    AccountShare a1 = new AccountShare();
    a1.AccountId = a.id;
    system.debug('aUserAccMap.get(a.id)' + aUserAccMap.get(a.parentid));
    a1.UserOrGroupId =uid;
    a1.AccountAccessLevel = 'edit';
    a1.OpportunityAccessLevel ='read';
    sListMap.put(a.id,a1);
       }
}
        }
         Database.SaveResult[] srList1 = Database.insert(sListMap.values(), false);
        for (Database.SaveResult sr : srList1) {
            if (!sr.isSuccess()) {
                System.debug('Successfully inserted ===== ' + sListMap);
               // lstSubId.add(sr.getId());
            }
        }
        }
        String wrapJSON;
        String wrapAgreeJSON;
        for(Contact con:conList){
            system.debug('domain'+con.Accountid);
            system.debug('>>>>mail'+con.Email);
            if( con.RecordTypeId == gsRecordTypeID && con.IsTriggerRunning__c && accMap.get(con.Accountid).recordtypeid ==gsaccRecordTypeID){
                ContactWrapperJson conWrap = new ContactWrapperJson();
                conWrap.billingProfile = new ContactWrapperJson.cls_BillingProfile();
                conWrap.billingProfile.defaultAddress = new ContactWrapperJson.cls_DefaultAddress();
                
                conWrap.CompanyProfile = new ContactWrapperJson.cls_CompanyProfile();
                
                conWrap.CompanyProfile.Domain =accMap.get(con.Accountid).Domain__c;
                
                conWrap.billingProfile.email = con.Email;
                //conWrap.billingProfile.culture = 'en-AU';
                conWrap.billingProfile.language = 'en';
                conWrap.billingProfile.companyName = accMap.get(con.Accountid).Name;
                system.debug('con.MailingCountry' + con.MailingCountry);
                for(Country_Name_With_Country_Code__mdt c : [select id ,Country_Name__c,Language__c,label from Country_Name_With_Country_Code__mdt where Country_Name__c=: con.MailingCountry  ]){
                                        conWrap.billingProfile.defaultAddress.country = c.Label;
                                       conWrap.billingProfile.culture = c.Language__c;
                    system.debug(' conWrap.billingProfile.defaultAddress.country' +  conWrap.billingProfile.defaultAddress.country);
                    system.debug('conWrap.billingProfile.culture' + conWrap.billingProfile.culture);
                        
                    } 
              
                //conWrap.billingProfile.defaultAddress.country = ;
                if( con.MailingState !=  null){
                         conWrap.billingProfile.defaultAddress.region =  con.MailingState;
                           conWrap.billingProfile.defaultAddress.state = con.MailingState;
                } else{
                        conWrap.billingProfile.defaultAddress.region =  con.Mailing_State__c;
                       conWrap.billingProfile.defaultAddress.state = con.Mailing_State__c;
                    }
                //conWrap.billingProfile.defaultAddress.region =  con.MailingState;
                conWrap.billingProfile.defaultAddress.city = con.MailingCity;
                //conWrap.billingProfile.defaultAddress.state = con.MailingState;
                conWrap.billingProfile.defaultAddress.addressLine1 = con.MailingStreet;
                conWrap.billingProfile.defaultAddress.postalCode = con.MailingPostalCode;
                conWrap.billingProfile.defaultAddress.firstName = con.FirstName;
                conWrap.billingProfile.defaultAddress.lastName = con.LastName;
                conWrap.billingProfile.defaultAddress.phoneNumber = con.Phone;
                wrapJSON= JSON.serialize(conWrap);
                
                
                
                AggrementWrapperJson aggrementWrap = new AggrementWrapperJson();
                aggrementWrap.primaryContact = new AggrementWrapperJson.cls_primaryContact();
                
                
                aggrementWrap.templateId = '117a77b0-9360-443b-8795-c6dedc750cf9';
                aggrementWrap.dateAgreed = string.valueof(Date.today ().addDays (-1));
                aggrementWrap.type = 'MicrosoftCustomerAgreement' ;
                aggrementWrap.primaryContact.email = con.Email;
                
                aggrementWrap.primaryContact.firstName = con.FirstName;
                aggrementWrap.primaryContact.lastName = con.LastName;
                aggrementWrap.primaryContact.phoneNumber = con.Phone;
                wrapAgreeJSON= JSON.serialize(aggrementWrap);
            }
        }
        if(wrapAgreeJSON !=  null && wrapAgreeJSON.length()>0){
            createCustomer(wrapJSON,accRecId,wrapAgreeJSON);
        }
    }
    @future(callout = true)
    public static void createCustomer(string body,string accRecId,string wrapAgreeJSON){
        String endpoint =MS_Constants.ENDPOINTURL_CUST;
        createCustomerWrapper deserializeResponse = new createCustomerWrapper();
        string access_token = getAccesstoken.GetaccessTokenCallout();
        account ac = [select id,Domain__c from account where id=:accRecId limit 1];
        system.debug('bodybodybody' + body);
        //body ='{"CompanyProfile": {"Domain": "Vooegapigirikon26.onmicrosoft.com"},"billingProfile": {"email": "rohit.dua@informa.com","culture": "en-AU","language": "en","companyName": "Girikon","defaultAddress": {"country": "AU","region": "delhi","city": "delhi","state": "delhi","addressLine1": "ROhini","postalCode": "1234","firstName": "rohit1","lastName": "duaapihit","phoneNumber": "8588007709"}}}';
        system.debug('access_token' + access_token);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('POST');
        request.setTimeout(120000);
        request.setHeader('Authorization','Bearer '+access_token); 
        request.setHeader('Content-Type', 'application/json');
        request.setbody(body);
        
        HttpResponse response = http.send(request);
        //             // Parse the JSON response
        if (response.getStatusCode() == 201) {
            deserializeResponse = createCustomerWrapper.parse(response.getBody());
            System.debug('The status code returned was not expected: ' +
                         response.getBody());
            String endpoint1 = MS_Constants.ENDPOINTURL_CUST+'/'+ deserializeResponse.id +'/agreements';
            
            system.debug('access_token' + wrapAgreeJSON);
            Http http1 = new Http();
            HttpRequest request1 = new HttpRequest();
            request1.setEndpoint(endpoint1);
            request1.setMethod('POST');
            request1.setTimeout(120000);
            request1.setHeader('Authorization','Bearer '+access_token); 
            request1.setHeader('Content-Type', 'application/json');
            request1.setbody(wrapAgreeJSON);
            HttpResponse response1 = http.send(request1);
            //             // Parse the JSON response
            if (response1.getStatusCode() == 201) {
                System.debug('The status code returned was not expected: 9595959599595' +
                             response.getBody());
                Account a= new account();
                
                a.Microsoft_ID__c = deserializeResponse.id;
                if(deserializeResponse.userCredentials != null){
                    a.User_Name__c = deserializeResponse.userCredentials.userName +'@' +ac.Domain__c;
                    a.Temp_Password__c = deserializeResponse.userCredentials.password;
                }
                a.Id=accRecId;
                update a;
            }else{
                System.debug('eeror' + response.getBody());
                errorwrapper deserializeResponse1 = errorwrapper.parse(response1.getBody());
                system.debug('109109' + deserializeResponse1.message);
            }
            //createCustomerWrapper deserializeResponse = createCustomerWrapper.parse(response.getBody());//,getCustomerWrapper.parse.class);
        } else {
            
            errorwrapper deserializeResponse1 = errorwrapper.parse(response.getBody());
            //system.debug('deserializeResponse' + deserializeResponse.message);
            if(deserializeResponse1.message != null){
                Account a= new account();
                a.Sync__c = True;
                a.Sync_Error__c= deserializeResponse1.message; 
                a.Id=accRecId;
                update a;
            }
            //return 'error';
            //System.debug(response.getBody());
            //return  deserializeResponse.message;
        }
    }
    
    Public static void updateBilllingProfile(map<id,Contact> oldconMap,map<id,Contact>newConMap){
        set<string> aIdSet = new set<string>();
        list<Account>alist= new list<Account>();
        set<string> contactId = new set<string>();
        map<string,string> mID =  new map<String,string>();
        if(newConMap.size()>0){
            for(Contact c:  newConMap.values()){                                
                if(c.RecordTypeId == gsRecordTypeID && oldconMap.get(c.id).email != c.email ||
                   oldconMap.get(c.id).firstName !=  c.firstName ||
                   oldconMap.get(c.id).lastname !=  c.lastname ||
                   oldconMap.get(c.id).MailingCity !=  c.MailingCity ||
                   oldconMap.get(c.id).MailingCountry !=  c.MailingCountry ||
                   oldconMap.get(c.id).MailingPostalCode !=  c.MailingPostalCode ||
                   oldconMap.get(c.id).MailingState !=  c.MailingState ||
                   oldconMap.get(c.id).Mailing_State__c !=  c.Mailing_State__c ||
                   oldconMap.get(c.id).MailingStreet !=  c.MailingStreet ||
                   oldconMap.get(c.id).Phone !=  c.Phone) {
                       aIdSet.add(c.AccountId);
                       Account a= new account();
                       a.BillingCity = c.MailingCity;
                       a.BillingCountry = c.MailingCountry;
                       a.BillingPostalCode =  c.MailingPostalCode;
                       if( c.MailingState !=  null){
                        
                           a.BillingState = c.MailingState;
                } else{
                       a.Billing_State__c = c.Mailing_State__c;
                    }
                       //a.BillingState = c.MailingState;
                       a.BillingStreet = c.MailingStreet;
                       a.id =  c.AccountId;
                       alist.add(a);
                       contactId.add(c.id);
                   }
            }
            if(alist.size()>0){
                update alist;
            }
            if(aIdSet.size()>0){
                for(Account a :  [select id,Microsoft_ID__c from account where id IN: aIdSet ])
                {
                    mID.put(a.Microsoft_ID__c,a.id);
                }
                updateCustomer(mID,contactId);
            }
            
        }
    }
    
    @future(callout = true)
    public static void updateCustomer(map<string,string> mID,set<string>contactId) {
        list<contact> clist = new list<contact>();
        for(string microId :mID.keyset() ){
            String endpoint = MS_Constants.ENDPOINTURL_CUST +'/'+ microId ;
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
                if(deserializeResponse.id == microId){
                    for(contact c: [select id , email,MailingAddress, firstname,lastname,phone,MailingCity,MailingPostalCode,MailingStreet,MailingCountry,MailingState,Mailing_State__c from contact where accountId = : mID.get(microId)]  ){
                        System.debug('The status code returned was not expected: ' +
                                     response.getStatusCode() + ' ' + response.getStatus() + '' + response.getBody());
                        //,getCustomerWrapper.parse.class);
                        
                        UpdateBillingWrapper fromJSONInstance = new UpdateBillingWrapper();
                        fromJSONInstance.Id = deserializeResponse.BillingProfile.id;
                        fromJSONInstance.FirstName = c.FirstName ;
                        fromJSONInstance.LastName =c.LastName;
                        fromJSONInstance.Email =c.Email ;
                        
                        
                        //fromJSONInstance.country = 'AU';
                         for(Country_Name_With_Country_Code__mdt c1 : [select id ,Country_Name__c,Language__c,label from Country_Name_With_Country_Code__mdt where Country_Name__c=: c.MailingCountry  ]){
               fromJSONInstance.culture = c1.Language__c;
                        
                    }
                     /*   if(Country_Name_With_Country_Code__mdt.getInstance(c.MailingCountry)!= null){
                        fromJSONInstance.culture = Country_Name_With_Country_Code__mdt.getInstance(c.MailingCountry).Language__c;
                        }*/
                        fromJSONInstance.Language = 'en';
                        fromJSONInstance.CompanyName = deserializeResponse.BillingProfile.CompanyName;
                        
                        UpdateBillingWrapper.ClsDefaultAddress defaultAddress = new UpdateBillingWrapper.ClsDefaultAddress();
                       for(Country_Name_With_Country_Code__mdt c2 : [select id ,Country_Name__c,Language__c,label from Country_Name_With_Country_Code__mdt where Country_Name__c=: c.MailingCountry  ]){
                                        defaultAddress.country =c2.Label;
                        
                    }
                       /* if(Country_Name_With_Country_Code__mdt.getInstance(c.MailingCountry)!= null){
                        defaultAddress.country = Country_Name_With_Country_Code__mdt.getInstance(c.MailingCountry).Label;
                        }*/
                        defaultAddress.City =c.MailingCity;
                        if(c.MailingState != null){
                            defaultAddress.State =c.MailingState ;
                        }else{
                          defaultAddress.State =c.Mailing_State__c;
                        }
                        //defaultAddress.State =c.MailingState ;
                        defaultAddress.Region = c.MailingStreet ;
                        defaultAddress.AddressLine1 = c.MailingStreet;
                        defaultAddress.PostalCode = c.MailingPostalCode;
                        defaultAddress.FirstName =c.FirstName ;
                        defaultAddress.LastName = c.LastName;
                        defaultAddress.PhoneNumber = c.Phone;
                        
                        fromJSONInstance.DefaultAddress = defaultAddress;
                        
                        UpdateBillingWrapper.ClsAttributes attributes = new UpdateBillingWrapper.ClsAttributes();
                        attributes.Etag = deserializeResponse.BillingProfile.attributes.etag;
                        attributes.ObjectType = 'CustomerBillingProfile';
                        fromJSONInstance.Attributes = attributes;
                        String jsonString = JSON.serialize(fromJSONInstance);
                        Http http1 = new Http();
                        HttpRequest request1 = new HttpRequest();
                        request1.setEndpoint(MS_Constants.ENDPOINTURL_CUST+'/'+microId+'/profiles/billing');
                        request1.setMethod('PUT');
                        request1.setbody(jsonString);            
                        request1.setHeader('Authorization','Bearer '+access_token); 
                        request1.setHeader(MS_Constants.CONTENTTYPE, 'application/json');
                        HttpResponse response1 = http.send(request1);
                        // Parse the JSON response
                        if (response1.getStatusCode() != 201) {
                            contact co =  new contact();
                            co.MS_Sync_Status__c = 'MS Sync Completed';
                            co.Id= c.Id;
                            clist.add(co);
                            system.debug('jsonString'+jsonString);
                        }
                    }
                }
            }
        }
        system.debug('systemsystemsystemsystem' + clist);
        if(!clist.isempty()){
            update clist;
        }
    }
    //return jsonString;
    
}