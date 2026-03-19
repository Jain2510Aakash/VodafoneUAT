public class GetCustomerQueable implements Queueable ,Database.AllowsCallouts {
  public string  gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
    public List<account> accList = new list<Account>(); 
    public  string access_token = getAccesstoken.GetaccessTokenCallout();
    public void execute(QueueableContext context) {
      list<Account> aList = new list<Account>();
      list<Account> accExList = new list<Account>();
         map<string,account>aMap = new map<string,account>();
        for(Account a : [select id,Microsoft_ID__c,Domain__c from Account ]){
            aMap.put(a.Domain__c,a);
        }
       
        system.debug('access_token' + access_token);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(MS_Constants.ENDPOINTURL_CUST);
        request.setMethod(MS_Constants.METHOD_GET);
        request.setHeader('Authorization','Bearer '+access_token); 
        request.setHeader(MS_Constants.CONTENTTYPE, 'contentType');
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() != 201) {
            System.debug('The status code returned was not expected: ' +
            response.getStatusCode() + ' ' + response.getStatus() + '' + response.getBody());
            
           getCustomerWrapper  deserializeResponse = getCustomerWrapper.parse(response.getBody());//,getCustomerWrapper.parse.class);
         for( getCustomerWrapper.cls_items gCW:deserializeResponse.items){
              system.debug('!aMap.containskey(gCW.companyProfile.domain) ===' + !aMap.containskey(gCW.companyProfile.domain));
              system.debug('gCW.companyProfile.domain===' + gCW.companyProfile.domain);
              
             if(!aMap.containskey(gCW.companyProfile.domain)){
                Account acc =  new Account();
                acc.Domain__c =  gCW.companyProfile.domain;
                acc.Microsoft_ID__c  =  gCW.companyProfile.tenantId;
                acc.Resseler_Name__c = gCW.companyProfile.companyName;
                acc.Name = gCW.companyProfile.companyName;
                acc.RecordTypeId = gsRecordTypeID;
                system.debug(gCW);
                aList.add(acc);
              }else{
                Account accEx = new Account();
                accEx.Id = aMap.get(gCW.companyProfile.domain).ID;
                accExList.add(accEx);
              }
            
            }
            system.debug('aListaList' + aList);
           
            system.debug('deserializeResponse' + aList);
            //system.debug('(string)deserializeResponse.get(' + (string)deserializeResponse.get('access_token'));*/
            //return null;//(string)deserializeResponse.get('access_token');
        } else {
            System.debug(response.getBody());
           
            // return  response.getbody();
        }
       // } //for
        if(aList.size()>0){
            insert aList;
            accList.addall(aList);
        }
        if(!accExList.isEmpty()){
            accList.addall(accExList);
        }
        if(!test.isrunningtest()){
        System.enqueueJob(new CreateAccountContactque(accList,access_token));
        }
            //system.debug('(string)deserializeResponse.get(' + (string)deserializeResponse.get('access_token'));*/
            //return null;//(string)deserializeResponse.get('access_token');
        } 
    }