/*
Created By          : 
Created On          : 
@description        : 
Test Class          : MS_PriceBookTokenControllerTest (85%)

Modification log --
Modified By         : Girikon (Rohit Dua)
Modified On         : Oct 10, 2023
@descrption         : This class is a controller class of vf page which is used as a redirect url in MPC to get the access token for pricing api  */
public class MS_PriceBookTokenController {
    public MS_PriceBookTokenController(){
        /*String parameterValue = ApexPages.currentPage().getParameters().get('code');
system.debug('==parameterValue=='+parameterValue);
getRefreshToken(parameterValue);
*/
    }
    
    public PageReference fetchAccessToken(){
        String parameterValue = ApexPages.currentPage().getParameters().get('code');
        system.debug('==parameterValue=='+parameterValue);
        getRefreshToken(parameterValue);
        return null;       
    }
    public static List<String> reRunPricebatches() {
        List<String> classNames = new List<String>();
        for(Apex_class_setting__c clsSetting : [SELECT Id,csvIndex__c,name FROM Apex_class_setting__c where csvIndex__c != 0 and csvIndex__c != null]) {
            classNames.add(clsSetting.name);
        }
        return classNames;
    }
    public static void getRefreshToken(String parameterValue){
        
        HttpResponse httpResponse;
        Http http = new Http();
        HttpRequest httpRequest = new HttpRequest();
        String jsonBody = MS_Constants.GRANT_TYPE + MS_Constants.AUTH_CODE + '&redirect_uri='+ MS_Constants.REDIRECT_URI + '&code=' + parameterValue;
        //String jsonBody ='client_id=' + clientId + '&client_secret=' + clientkey+ '&grant_type=' +'authorization_code' + '&redirect_uri=https://vodafonepng--uat--c.sandbox.vf.force.com/apex/MS_GetPriceBookToken' + '&code=' + parameterValue;
        httpRequest.setEndpoint(MS_Constants.MS_NAMEDCREDENTIAL);
        httpRequest.setMethod(MS_Constants.METHOD_POST);
        system.debug('json' + System.JSON.serialize(jsonBody));
        httpRequest.setBody(jsonBody);
        httpRequest.setTimeout(20000);
        httpRequest.setHeader(MS_Constants.CONTENTTYPE, MS_Constants.CONTENTTYPE_VALUE);
        System.debug('# request body '+httpRequest);          
        httpResponse = http.send(httpRequest);
        
        if(httpResponse.getStatusCode() == 200  ){
            Map<String, Object> deserializeResponse = (Map<String, Object>) JSON.deserializeUntyped(httpResponse.getBody());
            System.debug('# httpResponse refresh token === '+deserializeResponse.get('refresh_token'));
            String refreshToken = String.valueOf(deserializeResponse.get('refresh_token'));
            
            // Insert the token in custom setting 
            List<Token_Setting__c> lstExistingData = [SelecT Id, name,Expiry_DateTime__c, Expires_IN__c,Token__c From Token_Setting__c Where Name = 'First_Load' limit 1];
            List<Token_Setting__c> lstUpsertData = new List<Token_Setting__c>();
            if(!lstExistingData.isEmpty()){
                for(Token_Setting__c objtk: lstExistingData){
                    if(objtk.Name =='First_Load'){
                        Token_Setting__c objSetting = new Token_Setting__c();
                        objSetting.Id = objtk.ID;
                        objSetting.Expires_IN__c = Integer.valueof(deserializeResponse.get('expires_in'));
                        dateTime dt= System.now().addSeconds(Integer.valueof(deserializeResponse.get('expires_in')));
                        objSetting.Expiry_DateTime__c = dt;
                        objSetting.Token__c = refreshToken;
                        lstUpsertData.add(objSetting);               
                    }
                }
            }
            else{
                Token_Setting__c objSetting = new Token_Setting__c();
                objSetting.Name ='First_Load';
                dateTime dt;
                if(deserializeResponse.get('expires_in')!= null && deserializeResponse.get('expires_in') != ''){
                    objSetting.Expires_IN__c = Integer.valueof(deserializeResponse.get('expires_in'));
                    dt= System.now().addSeconds(Integer.valueof(deserializeResponse.get('expires_in')));
                }
                objSetting.Expiry_DateTime__c = dt;               
                objSetting.Token__c = refreshToken;
                lstUpsertData.add(objSetting);
            }
            if(!lstUpsertData.isEmpty()){
                upsert lstUpsertData;
            }
            if(reRunPricebatches().isEmpty()) {
                fetchAccesstoekn(refreshToken);
                startSecondQueueable(refreshToken);
                startThirdQueueable(refreshToken);
                startfourthQueueable(refreshToken);
                updateMasterPriceBooks(); 
            }
            else {
                if(reRunPricebatches().contains('getPriceListMSService')) {
                    fetchAccesstoekn(refreshToken);
                }
                if(reRunPricebatches().contains('getPriceListMS')) {
                    startSecondQueueable(refreshToken);
                }
                if(reRunPricebatches().contains('getPriceListMSService_AU')) {
                    startThirdQueueable(refreshToken);
                }
                if(reRunPricebatches().contains('getPriceListMS_AU')) {
                    startfourthQueueable(refreshToken);
                }
            }
        }
    }
    @future(callout = true)
    public static void fetchAccesstoekn(String refreshToken){
        
        HttpResponse httpResponse1;
        Http http1 = new Http();
        HttpRequest httpRequest1 = new HttpRequest();
        String jsonBody1 = MS_Constants.GRANT_TYPE +'refresh_token' + '&scope=openid' + '&refresh_token=' + refreshToken;        
        //String jsonBody1 ='client_id=' + clientId + '&client_secret=' + clientkey+ '&grant_type=' +'refresh_token' + '&scope=openid' + '&refresh_token=' + refreshToken;
        httpRequest1.setEndpoint(MS_Constants.MS_NAMEDCREDENTIAL);
        httpRequest1.setMethod(MS_Constants.METHOD_POST);
        system.debug('jsonBody1' + System.JSON.serialize(jsonBody1));
        httpRequest1.setBody(jsonBody1);
        httpRequest1.setTimeout(20000);
        httpRequest1.setHeader(MS_Constants.CONTENTTYPE, MS_Constants.CONTENTTYPE_VALUE);
        
        System.debug('# request body '+httpRequest1);          
        httpResponse1 = http1.send(httpRequest1);
        if(httpResponse1.getStatusCode() == 200){
            
            Map<String, Object> deserializeResponse1 = (Map<String, Object>) JSON.deserializeUntyped(httpResponse1.getBody());             
            System.debug('# httpResponse '+ deserializeResponse1.get(MS_Constants.STR_ACCESSTOKEN));
            system.debug('token: '+string.valueof(deserializeResponse1.get(MS_Constants.STR_ACCESSTOKEN)));
            System.enqueueJob(new getPriceListMSService(string.valueof(deserializeResponse1.get(MS_Constants.STR_ACCESSTOKEN)))); 
        }
    }
    
    @future(callout = true)
    public static void startSecondQueueable(String refreshToken){
        
        HttpResponse httpResponse1;
        Http http1 = new Http();
        HttpRequest httpRequest1 = new HttpRequest();
        String jsonBody1 = MS_Constants.GRANT_TYPE +'refresh_token' + '&scope=openid' + '&refresh_token=' + refreshToken;        
        //String jsonBody1 ='client_id=' + clientId + '&client_secret=' + clientkey+ '&grant_type=' +'refresh_token' + '&scope=openid' + '&refresh_token=' + refreshToken;
        httpRequest1.setEndpoint(MS_Constants.MS_NAMEDCREDENTIAL);
        httpRequest1.setMethod(MS_Constants.METHOD_POST);
        system.debug('jsonBody1' + System.JSON.serialize(jsonBody1));
        httpRequest1.setBody(jsonBody1);
        httpRequest1.setTimeout(20000);
        httpRequest1.setHeader(MS_Constants.CONTENTTYPE, MS_Constants.CONTENTTYPE_VALUE);
        System.debug('# request body '+httpRequest1);          
        httpResponse1 = http1.send(httpRequest1);
        if(httpResponse1.getStatusCode() == 200){
            
            Map<String, Object> deserializeResponse1 = (Map<String, Object>) JSON.deserializeUntyped(httpResponse1.getBody());             
            System.debug('# httpResponse '+ deserializeResponse1.get(MS_Constants.STR_ACCESSTOKEN));
            Integer delayInMinutes = 2;
            ID jobID = System.enqueueJob(new getPriceListMS(string.valueof(deserializeResponse1.get(MS_Constants.STR_ACCESSTOKEN))), delayInMinutes);
            //System.enqueueJob(new getPriceListMS_AU(string.valueof(deserializeResponse1.get(MS_Constants.STR_ACCESSTOKEN))));  
        }
    }
    
    @future(callout = true)
    public static void startThirdQueueable(String refreshToken){
        
        HttpResponse httpResponse1;
        Http http1 = new Http();
        HttpRequest httpRequest1 = new HttpRequest();
        String jsonBody1 = MS_Constants.GRANT_TYPE +'refresh_token' + '&scope=openid' + '&refresh_token=' + refreshToken;        
        //String jsonBody1 ='client_id=' + clientId + '&client_secret=' + clientkey+ '&grant_type=' +'refresh_token' + '&scope=openid' + '&refresh_token=' + refreshToken;
        httpRequest1.setEndpoint(MS_Constants.MS_NAMEDCREDENTIAL);
        httpRequest1.setMethod(MS_Constants.METHOD_POST);
        system.debug('jsonBody1' + System.JSON.serialize(jsonBody1));
        httpRequest1.setBody(jsonBody1);
        httpRequest1.setTimeout(20000);
        httpRequest1.setHeader(MS_Constants.CONTENTTYPE, MS_Constants.CONTENTTYPE_VALUE);
        System.debug('# request body '+httpRequest1);          
        httpResponse1 = http1.send(httpRequest1);
        if(httpResponse1.getStatusCode() == 200){
            
            Map<String, Object> deserializeResponse1 = (Map<String, Object>) JSON.deserializeUntyped(httpResponse1.getBody());             
            System.debug('# httpResponse '+ deserializeResponse1.get(MS_Constants.STR_ACCESSTOKEN));
            Integer delayInMinutes = 4;
            ID jobID = System.enqueueJob(new getPriceListMSService_AU(string.valueof(deserializeResponse1.get(MS_Constants.STR_ACCESSTOKEN))), delayInMinutes);
        }
    }
    
    @future(callout = true)
    public static void startfourthQueueable(String refreshToken){
        
        HttpResponse httpResponse1;
        Http http1 = new Http();
        HttpRequest httpRequest1 = new HttpRequest();
        String jsonBody1 = MS_Constants.GRANT_TYPE +'refresh_token' + '&scope=openid' + '&refresh_token=' + refreshToken;        
        //String jsonBody1 ='client_id=' + clientId + '&client_secret=' + clientkey+ '&grant_type=' +'refresh_token' + '&scope=openid' + '&refresh_token=' + refreshToken;
        httpRequest1.setEndpoint(MS_Constants.MS_NAMEDCREDENTIAL);
        httpRequest1.setMethod(MS_Constants.METHOD_POST);
        system.debug('jsonBody1' + System.JSON.serialize(jsonBody1));
        httpRequest1.setBody(jsonBody1);
        httpRequest1.setTimeout(20000);
        httpRequest1.setHeader(MS_Constants.CONTENTTYPE, MS_Constants.CONTENTTYPE_VALUE);
        System.debug('# request body '+httpRequest1);          
        httpResponse1 = http1.send(httpRequest1);
        if(httpResponse1.getStatusCode() == 200){
            
            Map<String, Object> deserializeResponse1 = (Map<String, Object>) JSON.deserializeUntyped(httpResponse1.getBody());             
            System.debug('# httpResponse '+ deserializeResponse1.get(MS_Constants.STR_ACCESSTOKEN));
            Integer delayInMinutes = 6;
            ID jobID = System.enqueueJob(new getPriceListMS_AU(string.valueof(deserializeResponse1.get(MS_Constants.STR_ACCESSTOKEN))), delayInMinutes);
        }
    }
    
    @future
    public static void updateMasterPriceBooks(){
        Integer delayInMinutes = 8;
        ID jobID = System.enqueueJob(new updateMasterPriceBooks(), delayInMinutes);  
        Miscrosoft_Subscription__c mSubs = Miscrosoft_Subscription__c.getValues('Batch Completion Check');
        mSubs.Batch_Id__c = jobID;
        update mSubs;
    }
    
    @AuraEnabled(cacheable=true)
    public static String getAccessToken() {
        String strreturn ='token';
        List<Token_Setting__c> lstExistingData = [SelecT Id, name,Expiry_DateTime__c, Expires_IN__c,Token__c From Token_Setting__c Where Name = 'First_Load' limit 1];
        if(!lstExistingData.isEmpty()){
            system.debug('=========lstExistingData[0].Expires_IN__c======='+lstExistingData[0].Expires_IN__c);
            system.debug('=========lstExistingData[0].Expires_IN__c======='+system.now() +'=='+lstExistingData[0].Expiry_DateTime__c);
            if(system.now() < lstExistingData[0].Expiry_DateTime__c){
                //get existing access token 
                system.debug('===if===Token__c===='+lstExistingData[0].Token__c);
                if(reRunPricebatches().isEmpty()) {
                    fetchAccesstoekn(lstExistingData[0].Token__c);
                    startSecondQueueable(lstExistingData[0].Token__c);
                    startThirdQueueable(lstExistingData[0].Token__c);
                    startfourthQueueable(lstExistingData[0].Token__c);
                    updateMasterPriceBooks();
                }
                else {
                    if(reRunPricebatches().contains('getPriceListMSService')) {
                        fetchAccesstoekn(lstExistingData[0].Token__c);
                    }
                    if(reRunPricebatches().contains('getPriceListMS')) {
                        startSecondQueueable(lstExistingData[0].Token__c);
                    }
                    if(reRunPricebatches().contains('getPriceListMSService_AU')) {
                        startThirdQueueable(lstExistingData[0].Token__c);
                    }
                    if(reRunPricebatches().contains('getPriceListMS_AU')) {
                        startfourthQueueable(lstExistingData[0].Token__c);
                    }
                }
                strreturn = 'token';
            }else{
                strreturn = 'url';
            }
        }
        else{
            //system.debug('===else===Token__c===='+lstExistingData[0].Token__c);  
            strreturn = 'url';      
        }
        return strreturn;
    }
}