global class GetSubscriptionBtach implements Database.Batchable<sObject>,Database.AllowsCallouts,database.stateful {
    public string recordtype = 'Reseller_Account';
    public List<Subscription__c> sList = new List<Subscription__c>();    
    public string  gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Reseller Account').getRecordTypeId();
    public string access_token = getAccesstoken.GetaccessTokenCallout();
    string mid= 'cdf57859-3e0c-4953-b31e-e9c0ad9f3172';
    public String query = 'Select ID,Microsoft_ID__c, Name, ParentId,(select id from contacts) from Account where Microsoft_ID__c != null';//  +' Microsoft_ID__c = \'' + string.escapesingleQuotes(mid) +'\'';// Microsoft_ID__c =: cdf57859-3e0c-4953-b31e-e9c0ad9f3172' ;
    public Map<String, PricebookEntry> mapUnitprice = new Map<String, PricebookEntry>();
    public Map<String, PricebookEntry> mapUnitpriceAU = new Map<String, PricebookEntry>();
    public Map<String ,Subscription_Line_Item__c> maplineItems = new Map<String, Subscription_Line_Item__c>();
    public Map<String ,Subscription_Line_Item__c> databasemaplineItems = new Map<String, Subscription_Line_Item__c>();
    public  Map<String, Subscription__c> mapExistingSub = new Map<String, Subscription__c>();
    public  Map<String, Subscription__c> mapSublinesupdate = new Map<String, Subscription__c>();
    public List<PricebookEntry> lstPriceEntries = new List<PricebookEntry>();
    public Map<String, Subscription__c> mapSubscription = new Map<String ,Subscription__c>();
    public set<string> subsId = new set<string>();
    public  Map<String,GetSubscriptionMSWrapper> mapResponse = new Map<String,GetSubscriptionMSWrapper>();
    public  Map<String,GetSubscriptionMSWrapper> mapResponse1 = new Map<String,GetSubscriptionMSWrapper>();
    public map<string,List<Contact>> mapCon = new map<string,List<Contact>>();
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext BC, List<Account> accountrecords) {         
        String endpoint;
        Integer statuscode =0;
        List<Subscription__c> sLis = new List<Subscription__c>();
        
        Map<String,String> mapAccount = new Map<String,String>();
        for(Subscription_Line_Item__c sl: [select id , Subscription__c,SubscriptionId__c from Subscription_Line_Item__c  ])
        {
            databasemaplineItems.put(sl.SubscriptionId__c,sl);
        }
        for(Account objAcc : accountrecords ){
            //String microId  ='3315f414-b865-4221-8352-b4151e6edd36';
            system.debug('access_token' + access_token);
            if(objAcc.Microsoft_ID__c != null){
                endpoint ='https://api.partnercenter.microsoft.com/v1/customers/'+ objAcc.Microsoft_ID__c+'/subscriptions';
                system.debug('endpoint' +endpoint );    
                
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                request.setEndpoint(endpoint);
                request.setMethod('GET');
                request.setHeader('Authorization','Bearer '+access_token); 
                request.setHeader('Content-Type', 'contentType');
                HttpResponse response = http.send(request);
                system.debug('========response=='+response.getBody()); 
                if (response.getStatusCode() == 200) {
                    statuscode = response.getStatusCode();
                    GetSubscriptionMSWrapper deserializeResponse = GetSubscriptionMSWrapper.parse(response.getBody());
                    mapResponse.put(objAcc.Microsoft_ID__c, deserializeResponse);
                    
                    mapAccount.put(objAcc.Microsoft_ID__c, objAcc.ParentId);  
                    for(GetSubscriptionMSWrapper.items i : deserializeResponse.Items){
                        if(!databasemaplineItems.containskey(i.id)){
                            mapResponse1.put(i.id,deserializeResponse);
                        }                        
                    }
                    
                }
                else{
                    system.debug('=====error===response=='+response.getStatusCode()); 
                }
            }
        }
        system.debug('========mapResponse=='+mapResponse1.size()+'=='+mapResponse1);
        system.debug('========mapResponse=='+mapResponse.size()+'=='+mapResponse);
        system.debug('========mapResponse=='+mapAccount.size() +'=='+mapAccount);
        system.debug('========statuscode=='+statuscode);
        if(statuscode == 200){
            createSubscription(mapResponse, mapAccount,mapResponse1);
        }
        
    }
    
    public void createSubscription(Map<String,GetSubscriptionMSWrapper> mapResponse, Map<String, String> mapAccount,Map<String,GetSubscriptionMSWrapper> mapResponse1){
        list<Subscription_Line_Item__c> slLiUperst = new list<Subscription_Line_Item__c>();
        system.debug('=====method ===mapResponse=='+mapAccount+'=='+mapAccount);
        List<Subscription__c> lstSubscription = new List<Subscription__c>();
        map<string,Subscription_Line_Item__c> slList = new map<string,Subscription_Line_Item__c>();
        
        String strBillingcycle;
        String StrStatus;
        
        // try{
        //Check for existing Subscription
        for(Subscription_Line_Item__c sl: [select id , Subscription__c from Subscription_Line_Item__c  where SubscriptionId__c =:mapResponse1.keyset()])
        {
            subsId.add(sl.Subscription__c);
        }
        system.debug('subsid' + subsId);
        for(Subscription__c objSub : [Select ID,Microsoft_ID__c, Contact__c , Account__c  From Subscription__c Where Id IN: subsId]){
            mapExistingSub.put(objSub.Microsoft_ID__c, objSub);        
        }
        system.debug('====mapExistingSub='+mapExistingSub);
        
        for(Contact objCon : [Select ID, AccountId, Account.Microsoft_ID__c From Contact where Account.Microsoft_ID__c=:mapResponse.keyset()]){
            if(mapCon.containsKey(objCon.Account.Microsoft_ID__c)){
                mapCon.get(objCon.Account.Microsoft_ID__c).add(objCon);
            }
            else{
                mapCon.put(objCon.Account.Microsoft_ID__c, new List<Contact>{objCon});
            }
        }
        system.debug('====mapCon='+mapCon.size()+'=='+mapCon);
        map<string,string>mID = new map<string,string>();
        // Subscription
        for(String strMId : mapResponse.keyset()){
            if(mapExistingSub!= null && mapExistingSub.containsKey(strMId)){mapSublinesupdate.put(strMId, mapExistingSub.get(strMId));
            }
            else if(mapExistingSub!= null && !mapExistingSub.containsKey(strMId)){
                //create new Subscrition
                system.debug('in else if');
                if(mapCon != null && mapCon.containsKey(strMId)){
                    for(Contact objcon:mapCon.get(strMId)){
						if(!mID.containskey(objcon.Account.Microsoft_ID__c)){
                        Subscription__c objSub = new Subscription__c(); 
                        objSub.Account__c = objcon.AccountId; 
                        
                        objSub.Start_Date__c = date.today();
                        objSub.Contact__c =  objcon.id;
                        objSub.Microsoft_ID__c  = objcon.Account.Microsoft_ID__c;
                        lstSubscription.add(objSub);
						mID.put(objcon.Account.Microsoft_ID__c,strMId);
						}
                    }
                }      
                system.debug('===lstSubscription='+lstSubscription.size() +'=='+lstSubscription);
            }else if(mapExistingSub == null){
                //create new Subscrition
                if(mapCon != null && mapCon.containsKey(strMId)){
                    for(Contact objcon: mapCon.get(strMId)){
						if(!mID.containskey(objcon.Account.Microsoft_ID__c)){ Subscription__c objSub = new Subscription__c(); objSub.Start_Date__c = date.today();
                        objSub.Contact__c =  objcon.id;objSub.Microsoft_ID__c  = objcon.Account.Microsoft_ID__c;
                        //objSub.Billing_Frequency__c = billingCycle
                        lstSubscription.add(objSub);
						mID.put(objcon.Account.Microsoft_ID__c,strMId);
						}
                    }
                }       
                system.debug('===lstSubscription='+lstSubscription.size() +'=='+lstSubscription);
            }
          			
        }
        system.debug('==final =lstSubscription='+lstSubscription.size() +'=='+lstSubscription);
        List<String> lstSubId = new List<String>();
        Database.SaveResult[] srList = Database.insert(lstSubscription, false);
        for (Database.SaveResult sr : srList) {
            if (sr.isSuccess()) {
                System.debug('Successfully inserted ===== ' + sr.getId());
                lstSubId.add(sr.getId());
            }
        }
        
        
        for(Subscription__c objS: [Select ID,Microsoft_ID__c, Contact__c , Account__c  From Subscription__c Where Microsoft_ID__c != null and (ID IN: lstSubId OR Microsoft_ID__c IN: mapExistingSub.keyset())]){
            mapSubscription.put(objS.Microsoft_ID__c, objS );
        }
        System.debug(' mapSubscription ===== ' +mapSubscription.size()+'=='+ mapSubscription);
        
        
        //Get existing subscription
        for(Subscription_Line_Item__c objExistinglines :[Select Id, SubscriptionId__c, Quantity__c,Billing_Cycle_End_Date__c, Billing_Cycle_Start_Date__c,Unit_Price__c, 
                                                         Account__c,  contact__c, Subscription__c, Subscription__r.Account__c, Subscription__r.Contact__c , Subscription__r.Account__r.Microsoft_ID__c
                                                         from Subscription_Line_Item__c Where Subscription__r.Account__r.Microsoft_ID__c IN: mapSubscription.keyset()]){
                                                             if(objExistinglines.SubscriptionId__c != null){                        
                                                                 maplineItems.put(objExistinglines.SubscriptionId__c, objExistinglines);
                                                             }
                                                             
                                                         }           
        system.debug('====maplineItems='+maplineItems.size() +'=='+maplineItems);
        lstPriceEntries = [Select id, Addon_Unit_Price__c, Product2Id, Product2.Term_Duration__c, Product2.Billing_Type__c, Product2.CatalogItemId__c, Product2.CatalogItemId_AU__c,Product2.SKU_ID__c, Product2.ProductCode, Pricebook2.name, Pricebook2.Account__c, Pricebook2.Account__r.name From PricebookEntry Where (Pricebook2.Name != 'Master ERP PriceBook' and  Pricebook2.Name != 'Master Unit PriceBook' and Pricebook2.Name !='Standard Price Book') and IsActive = true and Pricebook2.Account__c =: mapAccount.values()];
        
        for(PricebookEntry objPE :lstPriceEntries){
            if(objPE.Product2.Term_Duration__c != null){
                String key;// = objPE.Product2.Term_Duration__c+'-'+objPE.Product2.Billing_Type__c+'-'+objPE.Product2.CatalogItemId__c;
                if(objPE.Product2.Billing_Type__c =='Monthly'){
                    key = objPE.Product2.Term_Duration__c+'-'+'monthly'+'-'+objPE.Product2.SKU_ID__c +'-'+objPE.Product2.ProductCode ;
                }
                if(objPE.Product2.Billing_Type__c =='Annual'){
                    key = objPE.Product2.Term_Duration__c+'-'+'annual'+'-'+objPE.Product2.SKU_ID__c + '-'+objPE.Product2.ProductCode;
                }
                if(objPE.Product2.Billing_Type__c =='Triennial'){
                    key = objPE.Product2.Term_Duration__c+'-'+'triennial'+'-'+objPE.Product2.SKU_ID__c +'-'+objPE.Product2.ProductCode;
                }
                if(objPE.Product2.Billing_Type__c =='one_time'){
                    key = objPE.Product2.Term_Duration__c+'-'+'one_time'+'-'+objPE.Product2.SKU_ID__c +'-'+objPE.Product2.ProductCode;
                }
                mapUnitprice.put(key, objPE);
                
            }
            
        }//for
        
        system.debug('=mapUnitprice====='+mapUnitprice.size()+'=='+mapUnitprice);
        
        
        for(String strMId : mapResponse.keyset()){
            if(mapResponse.get(strMId).Items != null){
                for(GetSubscriptionMSWrapper.items objItems : mapResponse.get(strMId).Items){
                    
                    if(objItems != null){
                        system.debug('===objItems=Uri='+objItems.links.product.uri);
                        String strCountry ;
                        if(objItems.links != null){
                            String strUriCountry = objItems.links.sku.uri;
                            system.debug('===strUriCountry====='+strUriCountry);
                            strCountry = strUriCountry.substringAfter('country=');
                        }
                        system.debug('objItems.billingCycleobjItems.billingCycle' + objItems.billingCycle);                  
                        if(objItems.billingCycle =='monthly'){strBillingcycle ='Monthly';}else {strBillingcycle = objItems.billingCycle;}
                        if(objItems.billingCycle =='annual'){strBillingcycle ='Annual';}else {strBillingcycle = objItems.billingCycle;}
                        if(objItems.billingCycle =='triennial'){strBillingcycle ='Triennial';}else {strBillingcycle = objItems.billingCycle;}
                        if(objItems.billingCycle =='none'){strBillingcycle ='none';}else {strBillingcycle = objItems.billingCycle;}
                        if(objItems.status == 'active'){StrStatus='Active';}
                        else if(objItems.status == 'deleted'){StrStatus='Deleted';}else if(objItems.status == 'pending'){
                            StrStatus= 'Pending';
                        }else if(objItems.status == 'suspended'){ StrStatus ='Suspended';}
                        else{StrStatus = objItems.status;}
                        
                        system.debug('===objItems=='+objItems.ID + '=='+maplineItems.containskey(objItems.Id));
                        
                        if(maplineItems.containskey(objItems.Id) && objItems.Id == maplineItems.get(objItems.Id).SubscriptionId__c){
                            system.debug('==if=objItems=='+objItems.ID + '=='+maplineItems.get(objItems.Id).SubscriptionId__c);
                            // Update line
                            Subscription_Line_Item__c sl = new Subscription_Line_Item__c();
                            if(objItems.scheduledNextTermInstructions != null ){
                                if(objItems.scheduledNextTermInstructions.customTermEndDate != null){   
                                    sl.scheduled_Next_End_Date__c = date.valueof(objItems.scheduledNextTermInstructions.customTermEndDate);
                                }
                                if(objItems.scheduledNextTermInstructions.quantity != null){ 
                                    sl.scheduled_Next_Quantity__c = objItems.scheduledNextTermInstructions.quantity;
                                }
                                if(objItems.scheduledNextTermInstructions.product.billingCycle != null){ 
                                    sl.scheduled_Next_Billing_Cycle__c = objItems.scheduledNextTermInstructions.product.billingCycle;
                                }
                                if(objItems.scheduledNextTermInstructions.product.termDuration != null){ 
                                    sl.scheduled_Next_Term_Duration__c    = objItems.scheduledNextTermInstructions.product.termDuration;
                                }
                            }
                            if(objItems.scheduledNextTermInstructions != null ){
                                if(objItems.scheduledNextTermInstructions.customTermEndDate != null){   
                                    sl.scheduled_Next_End_Date__c = date.valueof(objItems.scheduledNextTermInstructions.customTermEndDate);
                                }
                                if(objItems.scheduledNextTermInstructions.quantity != null){ 
                                    sl.scheduled_Next_Quantity__c = objItems.scheduledNextTermInstructions.quantity;
                                }
                                if(objItems.scheduledNextTermInstructions.product.billingCycle != null){ 
                                    sl.scheduled_Next_Billing_Cycle__c = objItems.scheduledNextTermInstructions.product.billingCycle;
                                }
                                if(objItems.scheduledNextTermInstructions.product.termDuration != null){ 
                                    sl.scheduled_Next_Term_Duration__c    = objItems.scheduledNextTermInstructions.product.termDuration;
                                }
                            }else{
                                sl.scheduled_Next_End_Date__c= null;
                                sl.scheduled_Next_Quantity__c = null;
                                sl.scheduled_Next_Billing_Cycle__c = null;
                                sl.scheduled_Next_Term_Duration__c = null;
                            }
                            sl.Is_Trail__c = objItems.isTrial;
                            sl.Auto_Renew__c = objItems.autoRenewEnabled;
                            sl.ID = maplineItems.get(objItems.Id).Id;
                            sl.Status__c = StrStatus;
                            sl.SubscriptionId__c = objItems.id;
                            sl.Quantity__c  = objItems.quantity;
                            sl.Actual_Start_Date__c =date.valueof(objItems.creationDate);  //date.today();
                            /*if(objItems.billingCycleEndDate != null ){
                                sl.Billing_Cycle_End_Date__c = date.valueof(objItems.billingCycleEndDate);
                            }*/
                            if(objItems.commitmentEndDateTime != null ){
                                sl.Billing_Cycle_End_Date__c = date.valueof(objItems.commitmentEndDateTime);
                            }
                            if(objItems.autoRenewEnabled && (date.valueof(objItems.billingCycleEndDate) == system.today() || date.valueof(objItems.billingCycleEndDate) == system.today().adddays(-1))  ){
                                sl.Billing_Cycle_Start_Date__c    = system.today();
                            }
                            if(strBillingcycle == '' || strBillingcycle == null || strBillingcycle =='none'){
                                sl.Billing_Frequency__c = 'none';
                            }else{
                                sl.Billing_Frequency__c = strBillingcycle; 
                            }//objItems.billingCycle;
                            sl.Term_Duration__c = objItems.termDuration; 
                            sl.CatalogItemId__c = objItems.offerId;
                            system.debug('==strCountry=='+strCountry);
                            String keytoMatch = objItems.termDuration+'-'+strBillingcycle+'-'+objItems.offerId;
                            system.debug('==keytoMatch=='+keytoMatch);
                            if(maplineItems.containskey(objItems.Id) && maplineItems.get(objItems.Id).Unit_Price__c != null){
                            sl.Total_Price__c = objItems.quantity*maplineItems.get(objItems.Id).Unit_Price__c;
                            }
                            slLiUperst.add(sl);
                            system.debug('==if update='+slLiUperst.size()+ '=='+slLiUperst);     
                        }
                        else if(!maplineItems.containskey(objItems.Id)){
                            system.debug('==else if objItems=='+objItems.ID + '==');
                            system.debug('==else if strMId=='+strMId + '=='+mapSubscription.get(strMId));
                            // Create new lines 
                            Subscription_Line_Item__c sl = new Subscription_Line_Item__c();
                            sl.SubscriptionId__c = objItems.id;
                            if(objItems.scheduledNextTermInstructions != null ){
                                if(objItems.scheduledNextTermInstructions.customTermEndDate != null){   
                                    sl.scheduled_Next_End_Date__c = date.valueof(objItems.scheduledNextTermInstructions.customTermEndDate);
                                }
                                if(objItems.scheduledNextTermInstructions.quantity != null){ 
                                    sl.scheduled_Next_Quantity__c = objItems.scheduledNextTermInstructions.quantity;
                                }
                                if(objItems.scheduledNextTermInstructions.product.billingCycle != null){ 
                                    sl.scheduled_Next_Billing_Cycle__c = objItems.scheduledNextTermInstructions.product.billingCycle;
                                }
                                if(objItems.scheduledNextTermInstructions.product.termDuration != null){ 
                                    sl.scheduled_Next_Term_Duration__c    = objItems.scheduledNextTermInstructions.product.termDuration;
                                }
                            }
                            sl.Quantity__c  = objItems.quantity;
                            sl.Is_Trail__c = objItems.isTrial;
                            sl.Auto_Renew__c = objItems.autoRenewEnabled;
                            sl.Actual_Start_Date__c =date.valueof(objItems.creationDate);
                            system.debug('==strCountry=='+strCountry); 
                            string prodc;
                            string skcode;
                            
                            if(objItems.links != null && !objItems.offerId.contains(':')){
                                String strUriCountry = objItems.links.sku.uri;
                                system.debug('===strUriCountry====='+strUriCountry);
                                prodc= strUriCountry.substringAfter('products/').substringbefore('/skus');
                                skcode=strUriCountry.substringAfter('skus/').substringbefore('?country');
                                
                                //strCountry = strUriCountry.substringAfter('country=');
                            }
                            String keytoMatch;
                            system.debug('objItems.offerId' + objItems.offerId);
                            system.debug('keytoMatchkeytoMatch' + keytoMatch);
                            if(strBillingcycle == 'none' || strBillingcycle == '' || strBillingcycle == null){
                                if(objItems.offerId.contains(':') && objItems.offerId.split(':')[1] !=  null && objItems.offerId.split(':')[0] != null){
                                    keytoMatch  = objItems.termDuration+'-'+'one_time'+'-'+ objItems.offerId.split(':')[1] + '-'+ objItems.offerId.split(':')[0];
                                }else{
                                    keytoMatch  = objItems.termDuration+'-'+'one_time'+'-'+  skcode+'-'+ prodc ;
                                }
                            }
                            else{
                                if(objItems.offerId.contains(':') && objItems.offerId.split(':')[1] !=  null && objItems.offerId.split(':')[0] != null){
                                    keytoMatch  = objItems.termDuration+'-'+strBillingcycle+'-'+ objItems.offerId.split(':')[1] + '-'+objItems.offerId.split(':')[0] ;
                                }else{
                                    keytoMatch  = objItems.termDuration+'-'+strBillingcycle+'-'+  skcode+'-'+ prodc ;
                                }
                            }
                            
                            if(mapUnitprice != null && mapUnitprice.containskey(keytoMatch)){
                                sl.Product__c =mapUnitprice.get(keytoMatch).Product2Id ;
                                sl.Unit_Price__c = mapUnitprice.get(keytoMatch).Addon_Unit_Price__c;
                                sl.Total_Price__c = objItems.quantity * mapUnitprice.get(keytoMatch).Addon_Unit_Price__c;
                                
                            }
                            /*if(objItems.billingCycleEndDate != null){
                                sl.Billing_Cycle_End_Date__c = date.valueof(objItems.billingCycleEndDate);
                            }*/
                            if(objItems.commitmentEndDateTime != null){
                                sl.Billing_Cycle_End_Date__c = date.valueof(objItems.commitmentEndDateTime);
                            }
                            if(objItems.effectiveStartDate != null){
                                sl.Billing_Cycle_Start_Date__c    = date.valueof(objItems.effectiveStartDate);  
                            }                                 
                            sl.Billing_Frequency__c = objItems.billingCycle;
                            sl.Term_Duration__c = objItems.termDuration; 
                            if(strBillingcycle == '' || strBillingcycle == null || strBillingcycle =='none'){
                                sl.Billing_Frequency__c = 'none';
                            }else{
                                sl.Billing_Frequency__c = strBillingcycle; 
                            }//objItems.billingCycle;// objItems.billingCycle;
                            
                            sl.CatalogItemId__c = objItems.offerId; 
                            if(objItems.offerName.length() > 80)
                            {
                                sl.Name = objItems.offerName.substring(0, 80);
                                sl.Subscription_Name_2__c = objItems.offerName.substring(81, objItems.offerName.length());
                            }else{
                                sl.Name = objItems.offerName;
                            }
                            //sl.Name = objItems.offerName;  
                            if(objItems.productType != null){
                                if(objItems.productType.id == 'OnlineServicesNCE'){
                                    sl.Category__c  = 'OnlineService';
                                }else{ sl.Category__c  = 'Software';}
                            }
                            sl.Status__c = StrStatus; //objItems.status;
                            if(mapSubscription.containskey(strMId)){
                                sl.Account__c = mapSubscription.get(strMId).Account__c;
                                sl.contact__c = mapSubscription.get(strMId).Contact__c;
                                sl.Subscription__c = mapSubscription.get(strMId).ID;
                                
                            }
                            slLiUperst.add(sl);
                            system.debug('=else =if slList=mapExistingSub=='+slLiUperst.size()+ '=='+slLiUperst); 
                            
                        }
                        
                    }
                    
                }
            }
            
        }
        
        System.debug(' slLiUperst ==final=== ' + slLiUperst.size() +'=='+slLiUperst);
        if(!slLiUperst.isEmpty()){
            database.upsert(slLiUperst,false);
            //upsert slLiUperst;
        }
        // }catch(Exception ex){
        //  system.debug('====exception in Get subscription=='+ex.getMessage());
        //}  
    }
    
    global void finish(Database.BatchableContext BC){ 
        system.debug('sListsListsListsList' + sList);
        //GetSubscriptionLineItemBtach getRecs = new GetSubscriptionLineItemBtach(sList);
        //database.executeBatch(getRecs,60);
    }
}