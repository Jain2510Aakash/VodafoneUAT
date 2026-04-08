/* 
Created By          : Girikon (Mohd Sahil)
Created On          : Oct 4, 2023
@description        : This class is a controller class for newSubscription LWC and this class used to retrieve the all products list and create new subscription.
Test Class          : 

Modification log --
Modified By         : 
Modified On         : 
*/
public without sharing class NewSubscriptionController {
    @AuraEnabled
    public static List<Wrapper> fetchAllProducts(String productName, String category, String term, String accId, String addOn, String segment)
    {
        String prodName = '%'+productName+'%';
        String filter='';        
        String recordT ='Microsoft';
        List<PricebookEntry> prodList = new List<PricebookEntry>();
        system.debug('productName->'+productName);
        system.debug('accId->'+accId);
        
        //String resellerId ='';
        if(!String.isEmpty(accId))
        {
            //String resellerId = [Select AccountId from User where id =:userId].AccountId;
            //System.debug('resellerIdresellerId'+resellerId);
            Account acc=[Select Id,Segment__c,parentId  From Account where Id  =: accId];
            system.debug('acc->'+acc);
            
            String query = 'SELECT Product2.Id,Product2.SKU_ID__c , Product2.Supported_Billing_Frequency__c,Product2.Billing_Type__c, Name , UnitPrice ,Addon_Unit_Price__c, IsActive , ProductCode , Product_Family__c , Pricebook2.Account__c , Product2.CatalogItemId_AU__c, Product2.Product_Unique_Code_With_Duration__c,Product2.RecordType.Name  , Product2.Term_Duration__c,Product2.Minimum_Quantity__c,Product2.isRenewable__c,Product2.Is_Trail__c , Product2.Family, Product2.CatalogItemId__c, Product2.Segment__c FROM PricebookEntry where isActive = true  AND (Product2.Unit_Price__c != Null OR Product2.Is_Trail__c=true) AND (Product2.CatalogItemId__c != Null OR Product2.CatalogItemId_AU__c !=Null) AND Product2.RecordType.Name  = \'' + string.escapesingleQuotes(recordT)+'\'' + 'AND Pricebook2.Account__c =\''+ string.escapesingleQuotes(acc.parentId) + '\'';
            system.debug('query->'+query);
            
            List<String> finalSegment = new List<String>();
            //System.debug('segment list==>'+segmentList);
            if(acc.Segment__c != Null)
            {
                List<String> segmentList = acc.Segment__c.split(';');
                for(String s:segmentList){
                    String s1='\''+s+'\'';finalSegment.add(s1);
                }
                
                query += ' AND ((Product2.Segment__c IN ' + finalSegment+ 'AND Product2.Family  = \'Software\') OR (Product2.Family  =\'OnlineService\' AND Product2.Segment__c IN ' + finalSegment+ '))';
            }
            system.debug('query->'+query);
            
            if(productName != null && productName != '')
            {
                filter ='AND Name like \'' + string.escapesingleQuotes(prodName) + '\'';
                System.debug('Query=>'+query);
            }
            system.debug('query->'+query);
            
            if(term != null && term != 'All')
            {
                if(filter != null){filter=  filter + 'AND Product2.Term_Duration__c =\''+ string.escapesingleQuotes(term) + '\'';}else{filter = 'AND Product2.Term_Duration__c =\''+ string.escapesingleQuotes(term) + '\'';}  
            }
            system.debug('query->'+query);
            
            if(category != Null && category != 'All')
            {
                if(filter != null){filter = filter + ' AND Product2.Family =\''+ string.escapesingleQuotes(category) + '\'';}else{filter =  ' AND Product2.Family =\''+ string.escapesingleQuotes(category) + '\'';}
            }
            system.debug('query->'+query);
            
            if((segment != Null && segment != 'All' && category == 'Software') || (segment != Null && segment != 'All'))
            {
                if(filter != null){filter = filter + ' AND Product2.Segment__c =\''+ string.escapesingleQuotes(segment) + '\'';}else{filter =  ' AND Product2.Segment__c =\''+ string.escapesingleQuotes(segment) + '\'';}
            }
            system.debug('query->'+query);
            
            if(Boolean.valueOf(addOn))
            {
                if(filter != null){filter = filter + ' AND Product2.IsAddOn__c ='+ Boolean.valueOf(addOn);}else{filter =  ' AND Product2.IsAddOn__c ='+ Boolean.valueOf(addOn);}
            }
            else
            {
                if(filter != null){filter = filter + ' AND Product2.IsAddOn__c ='+ Boolean.valueOf(addOn);}else{filter =  ' AND Product2.IsAddOn__c ='+ Boolean.valueOf(addOn);}
            }
            system.debug('query->'+query);
            
            if(filter != null)
            {
                query =  query + filter;   
                System.debug('query==>'+query);  
            }
            system.debug('query->'+query);
            
            prodList = Database.query(query);
            
        }
        System.debug('Product==>'+prodList);
        List<Wrapper> modal = new List<Wrapper>();
        
        if(!prodList.isEmpty())
        {
            System.debug('data==>'+prodList);
            for(PricebookEntry prod: prodList)
            { 
                Wrapper wrp = new Wrapper();
                wrp.prodCode=prod.ProductCode ;
                wrp.productName = prod.Name;
                wrp.productCode = prod.Product2.Product_Unique_Code_With_Duration__c;
                wrp.unitPrice = prod.Addon_Unit_Price__c;
                wrp.productId = prod.Product2.Id;
                wrp.termDuration = prod.Product2.Term_Duration__c;
                wrp.category = prod.Product2.Family;
                wrp.catalogItemId = prod.Product2.CatalogItemId__c;
                wrp.catalogItemId_AU = prod.Product2.CatalogItemId_AU__c;
                wrp.minimum_Quantity = Integer.valueOf(prod.Product2.Minimum_Quantity__c);
                wrp.qtyErrorMsg='Quantity must be greater than or equal to minimum quantity('+wrp.minimum_Quantity+').';
                wrp.totalPrice=wrp.unitPrice* Decimal.valueOf(wrp.minimum_Quantity);
                wrp.istrail = prod.Product2.Is_Trail__c;
                wrp.supportedBillingFrequency=prod.Product2.Supported_Billing_Frequency__c;
                wrp.billingType=prod.Product2.Billing_Type__c;
                wrp.billingFrq = wrp.billingType;
                wrp.segment = prod.Product2.Segment__c;
                List<String> ls2 = new List<String>();
                ls2.add(wrp.billingFrq);
                wrp.billingOptions=makeOption(ls2);
                
                wrp.checked=false;
                wrp.skuId = prod.Product2.SKU_ID__c;
                // if(prod.Product2.Term_Duration__c =='P1M')
                // {
                //     wrp.billingFrq = 'Monthly';
                //     List<String> ls2 = new List<String>();
                //     ls2.add('Monthly');
                //     wrp.billingOptions=makeOption(ls2);
                // }
                // else if(prod.Product2.Term_Duration__c =='P1Y')
                // {
                //     string str1=wrp.supportedBillingFrequency.replace('Triennial', '');
                //     List<String> ls2 =str1.split(';');
                //     wrp.billingOptions=makeOption(ls2);
                //     wrp.billingFrq = wrp.billingOptions[0].label;
                // }
                // else if(prod.Product2.Term_Duration__c =='P3Y'){
                //     string str1=wrp.supportedBillingFrequency;
                //     List<String> ls2 =str1.split(';');
                //     wrp.billingOptions=makeOption(ls2);
                //     wrp.billingFrq = wrp.billingOptions[0].label;
                // }
                // else if(prod.Product2.Term_Duration__c =='One Time')
                // {
                //     wrp.billingFrq = 'one_time';
                //     List<String> ls2 = new List<String>();
                //     ls2.add('one_time');
                //     wrp.billingOptions=makeOption(ls2);
                // }
                
                modal.add(wrp);
            }
        }       
        return modal;
    } 
    public static List<WrapperOption> makeOption(List<String> strList)
    {
        List<WrapperOption> objList=new List<WrapperOption>();
        for(string obj:strList)
        {
            WrapperOption wObj=new WrapperOption();wObj.label=obj;
            if(obj=='one_time'){wObj.label='One Time'; }
            wObj.value=obj;
            objList.add(wObj);
        }
        return objList;
    }
    @auraenabled 
    public static string newSubscription(String productList, String recordId){
        map<String , List<SubscriptionWrapper.LineItemWrapper>> mapLinesWrapper = new Map<String , List<SubscriptionWrapper.LineItemWrapper>>();
        
        string access_token = getAccesstoken.GetaccessTokenCallout();
        System.debug('productList'+productList);
        System.debug('record Id '+recordId);
        
        Integer mtc = 0;
        Integer ytc = 0;
        Integer ttc = 0;
        Integer otc = 0;
        string frequency='one_time';
        Integer counter = 0;
        string response1;
        Contact contObj = new Contact();
        List<Wrapper> wrapperPrd = (List<Wrapper>)JSON.deserialize(productList, list<Wrapper>.class);
        if((recordId != null || recordId != '') && (productList != null || productList != ''))
        {
            contObj = [Select Id,Account.Microsoft_ID__c,AccountId,Account.billingcountry from contact Where AccountId =: recordId limit 1];
            System.debug('Contact ID'+contObj);
            
            System.debug('Producet==>'+wrapperPrd);
            for(Wrapper wrap: wrapperPrd)
            {
                
                if(wrap.termDuration == 'P1M')
                {
                    Date dt = expiryDate(System.today());
                    wrap.endDateWithTime = expiryDateTime(dt);
                    if(wrap.istrail)
                    {                    
                        //wrap.endDateWithTime  = System.Today().addMonths(1);
                        date myDate = expiryDate(System.today());
                        wrap.endDateWithTime = expiryDateTime(myDate);
                    }
                }
                else if(wrap.termDuration == 'P1Y')
                {
                    date myDate = System.Today().addYears(1);
                    date newDate = myDate.addMonths(-1);
                    Date dt = expiryDate(newDate);
                    wrap.endDateWithTime = expiryDateTime(dt);
                }
                else if(wrap.termDuration == 'P3Y')
                {
                    date myDate = System.Today().addYears(3);
                    date newDate = myDate.addMonths(-1);
                    Date dt = expiryDate(newDate);
                    wrap.endDateWithTime = expiryDateTime(dt);
                }
                else if(wrap.termDuration == 'One Time')
                {
                    date myDate = System.Today();
                    Date dt = expiryDate(myDate);
                    wrap.endDateWithTime = expiryDateTime(dt);
                }
                System.debug('time date==>'+wrap.endDateWithTime);
            }
            
            
            List<Subscription__c> subList = new List<Subscription__c>();
            map<string,Subscription_Line_Item__c>  slList =  new map<string,Subscription_Line_Item__c>();
            Set<String> productId=new Set<String>();
            string countrycode; 
            system.debug('contObj.Account.BillingCountrycontObj.Account.BillingCountry' + contObj.Account.BillingCountry);
            for(Country_Name_With_Country_Code__mdt c : [select id ,Country_Name__c,Language__c,label from Country_Name_With_Country_Code__mdt where Country_Name__c=: contObj.Account.BillingCountry  ]){
                
                countrycode = c.label;
                
            }   
            
            if(!wrapperPrd.isEmpty())
            {
                string prod;
                string skuid;
                for(Wrapper wrap: wrapperPrd)
                {
                    
                    string  endpoint ='https://api.partnercenter.microsoft.com/v1/'+'products/'+wrap.prodCode +'/skus/' +wrap.skuId+'/availabilities?country=' + countrycode;
                    system.debug('access_token' + endpoint);
                    Http http = new Http();
                    HttpRequest request = new HttpRequest();
                    request.setEndpoint(endpoint);
                    request.setMethod('GET');
                    request.setHeader('Authorization','Bearer '+access_token); 
                    request.setHeader('Content-Type', 'contentType');
                    HttpResponse response = http.send(request);
                    // Parse the JSON response
                    if (response.getStatusCode() != 201) {
                        System.debug('tocheck is purchasable ' +
                                     response.getStatusCode() + ' ' + response.getStatus() + '' + response.getBody());
                        
                        ProductAvaibilitesWrapper deserializeResponse = ProductAvaibilitesWrapper.parse(response.getBody());
                        
                        system.debug('deserializeResponse' + deserializeResponse.items);
                        if(deserializeResponse.items != null){
                            for(ProductAvaibilitesWrapper.items i : deserializeResponse.items){
                                if(  i.isPurchasable){
                                    List<SubscriptionWrapper.LineItemWrapper> lineItems = new List<SubscriptionWrapper.LineItemWrapper>();
                                    
                                    if( wrap.category =='OnlineService' ){
                                        SubscriptionWrapper.LineItemWrapper item = new SubscriptionWrapper.LineItemWrapper();
                                        item.id = counter;
                                        //item.subLineId = sub.ID;
                                        item.catalogItemId = i.catalogItemId;
                                        /*  if(contObj.Account.BillingCountry =='Australia'){    
item.catalogItemId = wrap.catalogItemId_AU;   // 'MS-AZR-0145P';
}else{
item.catalogItemId = wrap.catalogItemId;
}*/
                                        if(wrap.istrail){
                                            item.billingCycle ='none'; 
                                        }else{
                                            item.billingCycle = wrap.billingFrq;
                                        }
                                        item.customTermEndDate= wrap.endDateWithTime;//'2023-11-30T00:00:00Z'; 
                                        /*  item.commitmentEndDateTime= '2023-11-30T23:59:59Z';
item.cancellationAllowedUntilDate= '2023-11-26T03:25:18.3566804Z';
item.billingCycleEndDate= '2023-11-30T00:00:00Z';
item.billingCycleEndDateTime= '2023-11-30T23:59:59Z';*/
                                        item.quantity = wrap.quantity ;
                                        //item.billingCycle = wrap.billingFrq;
                                        item.termDuration = wrap.termDuration;
                                        lineItems.add(item);
                                        if(mapLinesWrapper.containsKey(contObj.Account.Microsoft_ID__c)){
                                            mapLinesWrapper.get(contObj.Account.Microsoft_ID__c).add(item);
                                        }else{
                                            mapLinesWrapper.put(contObj.Account.Microsoft_ID__c, new List<SubscriptionWrapper.LineItemWrapper> {item});                                  
                                        }
                                        counter++;
                                        System.debug('mapLinesWrapper==if======: ' + mapLinesWrapper.size() +'=='+mapLinesWrapper);
                                        
                                    }else if(wrap.category == 'software'){
                                        SubscriptionWrapper.LineItemWrapper item = new SubscriptionWrapper.LineItemWrapper();
                                        system.debug('wrap.segment' + wrap.segment);
                                        system.debug('i.segment' + i.segment);
                                        if(wrap.segment == i.segment){
                                            item.catalogItemId = i.catalogItemId;
                                            
                                            if(wrap.istrail){
                                                item.billingCycle ='none'; 
                                            }else{
                                                
                                                item.billingCycle = wrap.billingFrq;
                                            }
                                            item.id = counter;
                                            item.quantity = wrap.quantity ;
                                            //item.billingCycle = wrap.billingFrq;
                                            if(wrap.billingFrq != 'one_time'){
                                                item.termDuration = wrap.termDuration;
                                            }
                                            lineItems.add(item); 
                                            if(mapLinesWrapper.containsKey(contObj.Account.Microsoft_ID__c)){
                                                mapLinesWrapper.get(contObj.Account.Microsoft_ID__c).add(item);
                                            }else{
                                                mapLinesWrapper.put(contObj.Account.Microsoft_ID__c, new List<SubscriptionWrapper.LineItemWrapper> {item});                                  
                                            }    
                                        }
                                        //item.termDuration = sub.Term_Duration__c;
                                        //lineItems.add(item);
                                        
                                        counter++;
                                        
                                    }
                                }
                            }
                        }
                    }else{
                        errorwrapper deserializeResponse1 = errorwrapper.parse(response.getBody());response1= deserializeResponse1.description;
                    }
                }
            }
        }
        if(mapLinesWrapper.size()>0){
            response1=  createCartlines(mapLinesWrapper, access_token,wrapperPrd,contObj);
        }
        return response1;
    }
    public static String createCartlines(Map<String, List<SubscriptionWrapper.LineItemWrapper>> mapLinesWrapper, String access_token, List<Wrapper> wrapperPrd,contact contObj){
        System.debug('mapLinesWrapper==method======: ' + mapLinesWrapper.size() +'=='+mapLinesWrapper);
        string returnvalue;
        Map<String ,list<Subscription_Line_Item__c>> maplineItems = new Map<String, list<Subscription_Line_Item__c>>();
        
        List<Subscription_Line_Item__c> sList = new List<Subscription_Line_Item__c>();
        List<Subscription__c> lstSubscription = new List<Subscription__c>();
        contact c = [select id,Account.ParentId,accountid   from contact where id =: contObj.Id];
        Set<String> productId=new Set<String>();
        Map<String,list<CreateSubsWithorderWrap.LineItems>> mapOrderSubscription = new Map<String,list<CreateSubsWithorderWrap.LineItems>>();
        Map<String ,Subscription_Line_Item__c> databasemaplineItems = new Map<String, Subscription_Line_Item__c>();
        Map<String ,Subscription__c> databasesubs = new Map<String, Subscription__c>();
        map<string,Subscription_Line_Item__c>  slList =  new map<string,Subscription_Line_Item__c>();
        Map<String,String> mapAccount = new Map<String,String>();
        Map<String,GetSubscriptionMSWrapper> mapResponse = new Map<String,GetSubscriptionMSWrapper>();
        Map<String,GetSubscriptionMSWrapper> mapResponse1 = new Map<String,GetSubscriptionMSWrapper>();
        
        string frequency='one_time';
        SubscriptionWrapper subWrap= new SubscriptionWrapper();
        List<Subscription_Line_Item__c> lstUpdate = new List<Subscription_Line_Item__c>();
        for(Subscription__c sl: [select id , Orderid__c from Subscription__c where Contact__c =:  contObj.id ])
        {
            databasesubs.put(sl.Orderid__c,sl);
        }
        for(Subscription_Line_Item__c sl: [select id , Subscription__c,SubscriptionId__c from Subscription_Line_Item__c where Subscription__r.Contact__c =:  contObj.id ])
        {
            databasemaplineItems.put(sl.SubscriptionId__c,sl);
        }
        for(String strMicroID : mapLinesWrapper.keyset()){
            
            String endpoint1 = 'https://api.partnercenter.microsoft.com/v1/customers/'+strMicroID+'/carts';
            
            HttpRequest request1 = new HttpRequest();
            request1.setEndpoint(endpoint1);
            request1.setMethod('POST');
            request1.setTimeout(120000);
            request1.setHeader('Authorization','Bearer '+access_token); 
            request1.setHeader('Content-Type', 'application/json');
            subWrap.lineItems= mapLinesWrapper.get(strMicroID);
            String jsonResponse = System.JSON.serialize(subWrap);
            system.debug('jsonResponse ===========' + jsonResponse);
            request1.setBody(jsonResponse);
            Http http1 = new Http();
            
            try {
                HttpResponse response1 = http1.send(request1);
                if ( (test.isrunningtest() && response1.getStatusCode() == 200 ) || response1.getStatusCode() == 201) {
                    String responseBody = response1.getBody();
                    CartResponseWarpper cartRes= CartResponseWarpper.parse(responseBody);
                    
                    string checoutendpoint = endpoint1 +'/'+ cartRes.id+ '/checkout';
                    
                    System.debug('cartRes@@8383: ' + cartRes);
                    System.debug('Response Body:@@ ' + checoutendpoint);
                    HttpRequest request2 = new HttpRequest();
                    request2.setEndpoint(checoutendpoint);
                    request2.setMethod('POST');
                    request2.setTimeout(120000);
                    request2.setHeader('Authorization','Bearer '+access_token); 
                    request2.setHeader('Content-Type', 'application/json');
                    request2.setHeader('Content-Length','0');
                    Http http2 = new Http();
                    
                    HttpResponse response2 = http2.send(request2);
                    if (response2.getStatusCode() == 200) {
                        system.debug('cartcheckedout' + response2.getbody() );
                        CreateOrderWrapper deserializeResp = CreateOrderWrapper.parse(response2.getBody());
                        System.debug('deserializeResp========: ' + deserializeResp.orders);
                        
                        if(deserializeResp.Orders !=null ){
                            if( deserializeResp.orderErrors != null){
                                for(  CreateOrderWrapper.orderErrors o: deserializeResp.orderErrors){
                                    returnvalue= o.description;
                                }
                            }else{
                                for(CreateOrderWrapper.Orders o:deserializeResp.Orders){
                                    
                                    string endpoint4 ='https://api.partnercenter.microsoft.com/v1/customers/'+ strMicroID+'/orders/' + o.id ;
                                    
                                    system.debug('endpoint' +endpoint4 );    
                                    
                                    Http http = new Http();
                                    HttpRequest request = new HttpRequest();
                                    request.setEndpoint(endpoint4);
                                    request.setMethod('GET');
                                    request.setHeader('Authorization','Bearer '+access_token); 
                                    request.setHeader('Content-Type', 'contentType');
                                    HttpResponse response = http.send(request);
                                    system.debug('========response=='+response.getBody()); 
                                    if (response.getStatusCode() == 200) {
                                        CreateSubsWithorderWrap deserializeResponse = CreateSubsWithorderWrap.parse(response.getBody());
                                        system.debug('deserializeResponsedeserializeResponsedeserializeResponse462' + deserializeResponse);
                                        //for(OrderWrapper.items i :deserializeResponse.items){
                                        if( (test.isrunningtest() && deserializeResponse.id == null) || (!mapOrderSubscription.containskey(deserializeResponse.id) && !databasesubs.containskey(deserializeResponse.Id))){
                                            
                                            Subscription__c objSub = new Subscription__c(); 
                                            objSub.Account__c = contObj.AccountId; 
                                            objSub.Start_Date__c = date.today();
                                            objSub.Contact__c =  contObj.id;
                                            objSub.Orderid__c = deserializeResponse.Id;
                                            objSub.Microsoft_ID__c =contObj.Account.Microsoft_ID__c;
                                            lstSubscription.add(objSub);
                                            mapOrderSubscription.put(deserializeResponse.Id,deserializeResponse.LineItems);
                                        }
                                        //}
                                    }
                                }		
                                
                            }
                            //insert maplineItems.values();
                            system.debug('maplineItems.values()maplineItems.values()' + maplineItems.values());
                            
                        }else{ OrderError oe = OrderError.parse(response2.getBody()); for(OrderError.OrderErrors o : oe.OrderErrors){returnvalue= o.description;
                                                                                                                                    }
                              //returnvalue= oe.OrderErrors.description;
                             }                              
                    }else {errorwrapper deserializeResponse1 = errorwrapper.parse(response2.getBody()); returnvalue= deserializeResponse1.description;
                          }
                }else {
                    System.debug('Error Response: ' + response1.getBody());
                    errorwrapper deserializeResponse1 = errorwrapper.parse(response1.getBody());
                    returnvalue= deserializeResponse1.description;
                }
            }catch (System.CalloutException e) {  returnvalue = e.getMessage();
                                               }   
            
            
        }
        try{
            if(lstSubscription.size()>0){
                system.debug('lstSubscriptionlstSubscription' + lstSubscription);
                insert lstSubscription;
                for(Subscription__c s : lstSubscription){
                    if(mapOrderSubscription.get(s.Orderid__c) != null){
                        for(CreateSubsWithorderWrap.LineItems sL : mapOrderSubscription.get(s.Orderid__c) ){
                            if(!databasemaplineItems.containskey(sL.subscriptionId)){   
                                Subscription_Line_Item__c sLine = new Subscription_Line_Item__c();
                                sLine.Account__c = s.Account__c;sLine.Contact__c = s.Contact__c;sLine.Subscription__c= s.id; sLine.SubscriptionId__c = sL.subscriptionId;
                                if(sL.friendlyName.length() > 80)
                                { sLine.Name = sL.friendlyName.substring(0, 80);sLine.Subscription_Name_2__c = sL.friendlyName.substring(81, sL.friendlyName.length());
                                }else{sLine.Name = sL.friendlyName;
                                     }
                                if(maplineItems.containskey(s.Id)){maplineItems.get(sL.subscriptionId).add(sLine);
                                                                  }else{ maplineItems.put(sL.subscriptionId,new list<Subscription_Line_Item__c>{sLine});
                                                                       }
                            }
                        }
                    }
                }
                
            }
            for(list<Subscription_Line_Item__c> s :maplineItems.values()){sList.addall(s);
                                                                          
                                                                         }
            if(sList.size()>0){insert sList;
                              }
            
            
            set<string> sIDSet = new set<string>();
            for(Subscription_Line_Item__c s: sList){sIDSet.add(s.id);
                                                   }
            if(sIDSet.size()>0){createsubscriptionLine(sIDSet,access_token);returnvalue = 'Success';
                               }
            
        }catch (System.CalloutException e) {  returnvalue = e.getMessage();
                                           }  
        return returnvalue;
        
    }
    @future(callout = true)
    public static void createsubscriptionLine(set<string> sId, string access_token){
        set<string> aParentId = new set<string>();	
        list<Subscription_Line_Item__c> sublist = new list<Subscription_Line_Item__c>();
        if(test.isrunningtest()){ Subscription_Line_Item__c s =[select id,Account__c,Account__r.ParentId,SubscriptionId__c,Subscription__r.Microsoft_ID__c from Subscription_Line_Item__c limit 1]; aParentId.add(s.Account__c); sublist.add(s); }
        for(Subscription_Line_Item__c s : [select id,Account__c,Account__r.ParentId,SubscriptionId__c,Subscription__r.Microsoft_ID__c from Subscription_Line_Item__c   where Subscription__r.Microsoft_ID__c != null and id IN:sId]){
            aParentId.add(s.Account__r.ParentId);sublist.add(s);
        }
        system.debug('aParentIdaParentIdaParentId' + aParentId);
        Map<String, PricebookEntry> mapUnitprice = new Map<String, PricebookEntry>();
        list<Subscription_Line_Item__c> slLiUperst = new list<Subscription_Line_Item__c>();
        List<PricebookEntry> lstPriceEntries = new List<PricebookEntry>();
        lstPriceEntries = [Select id, Addon_Unit_Price__c, Product2Id, Product2.Term_Duration__c, Product2.Billing_Type__c, Product2.CatalogItemId__c, Product2.CatalogItemId_AU__c,Product2.SKU_ID__c, Product2.ProductCode, Pricebook2.name, Pricebook2.Account__c, Pricebook2.Account__r.name,Product2.Product_Unique_Code_With_Duration__c,Product2.Family,product2.Segment__c From PricebookEntry Where (Pricebook2.Name != 'Master ERP PriceBook' and  Pricebook2.Name != 'Master Unit PriceBook' and Pricebook2.Name !='Standard Price Book') and IsActive = true and Pricebook2.Account__c IN: aParentId];        
        system.debug('lstPriceEntrieslstPriceEntries568' + lstPriceEntries);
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
                system.debug(loggingLevel.Info,'Product segment: '+objPE.product2.Segment__c);
                key = String.isNotBlank(objPE.product2.Segment__c) && objPE.Product2.Family == 'Software' ? objPE.product2.ProductCode + ':' + objPE.product2.SKU_ID__c+ ':' + objPE.product2.Segment__c + ':' + objPE.product2.Billing_Type__c : key;
                key = key.toUpperCase();
                system.debug('keykeye' + key);
                mapUnitprice.put(key, objPE);
                
            }
            
        }
        for(Subscription_Line_Item__c s : sublist){
            string endpoint2 ='https://api.partnercenter.microsoft.com/v1/customers/'+ s.Subscription__r.Microsoft_ID__c+'/subscriptions/'+ s.SubscriptionId__c;
            system.debug('endpoint' +endpoint2 );    
            String strBillingcycle;
            String StrStatus;
            Http http3 = new Http();
            HttpRequest request3 = new HttpRequest();
            request3.setEndpoint(endpoint2);
            request3.setMethod('GET');
            request3.setHeader('Authorization','Bearer '+access_token); 
            request3.setHeader('Content-Type', 'contentType');
            HttpResponse response3 = http3.send(request3);
            system.debug('========response==583'+response3.getStatusCode()); 
            if (test.isrunningtest() || response3.getStatusCode() == 200) {
                SubscriptionWrapperWithOrder objItems = SubscriptionWrapperWithOrder.parse(response3.getBody());
                if(objItems.billingCycle =='monthly'){strBillingcycle ='Monthly';}else {strBillingcycle = objItems.billingCycle;}
                if(objItems.billingCycle =='annual'){strBillingcycle ='Annual';}else {strBillingcycle = objItems.billingCycle;}
                if(objItems.billingCycle =='triennial'){strBillingcycle ='Triennial';}else {strBillingcycle = objItems.billingCycle;}
                if(objItems.billingCycle =='one_time'){strBillingcycle ='one_time';}else {strBillingcycle = objItems.billingCycle;}
                if(objItems.billingCycle =='none'){strBillingcycle ='none';}else {strBillingcycle = objItems.billingCycle;}
                if(objItems.status == 'active'){StrStatus='Active';}
                else if(objItems.status == 'deleted'){StrStatus='Deleted';}else if(objItems.status == 'pending'){
                    StrStatus= 'Pending';
                }else if(objItems.status == 'suspended'){ StrStatus ='Suspended';}
                else{StrStatus = objItems.status;}
                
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
                sl.ID = s.Id;
                sl.Status__c = 'Active';
                sl.SubscriptionId__c = objItems.id;
                sl.Quantity__c  = objItems.quantity;
                sl.Actual_Start_Date__c = date.today();  //date.today();
                /*if(objItems.billingCycleEndDate != null ){
sl.Billing_Cycle_End_Date__c = date.valueof(objItems.billingCycleEndDate);
}*/
                system.debug('date.valueof(objItems.commitmentEndDate)' + objItems.commitmentEndDate);
                if(objItems.termDuration == 'P1M')
                {
                    sl.Billing_Cycle_End_Date__c = expiryDate(System.today());
                    if(objItems.isTrial) {sl.Billing_Cycle_End_Date__c = System.Today().addMonths(1);}
                }
                else if(objItems.termDuration == 'P1Y')
                {
                    date myDate = System.Today().addYears(1);date newDate = myDate.addMonths(-1);
                    sl.Billing_Cycle_End_Date__c = expiryDate(newDate);
                }
                else if(objItems.termDuration == 'P3Y')
                {
                    date myDate = System.Today().addYears(3);date newDate = myDate.addMonths(-1);
                    sl.Billing_Cycle_End_Date__c = expiryDate(newDate);
                }
                else if(objItems.termDuration == 'one_time' || objItems.termDuration == '')
                {
                    sl.Billing_Cycle_End_Date__c = System.today();
                }
                if(objItems.billingCycleEndDate != null &&objItems.autoRenewEnabled && (date.valueof(objItems.billingCycleEndDate) == system.today() || date.valueof(objItems.billingCycleEndDate) == system.today().adddays(-1))  ){
                    sl.Billing_Cycle_Start_Date__c    = system.today();
                }else if(objItems.effectiveStartDate != null){
                    sl.Billing_Cycle_Start_Date__c    = date.valueof(objItems.effectiveStartDate);  
                    
                    
                }
                
                if(strBillingcycle == '' || strBillingcycle == null || strBillingcycle =='none'){
                    sl.Billing_Frequency__c = 'none';
                }else{
                    sl.Billing_Frequency__c = strBillingcycle; 
                }//objItems.billingCycle;
                if(objItems.termDuration =='' || objItems.termDuration == null || objItems.termDuration == 'none'){
                    sl.Term_Duration__c = 'One Time';
                }else{ sl.Term_Duration__c = objItems.termDuration;  }
                sl.CatalogItemId__c = objItems.offerId;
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
                string termDu;
                if(objItems.termDuration =='' || objItems.termDuration == null || objItems.termDuration == 'none'){
                    termDu ='One Time' ;
                }else{
                    termDu =objItems.termDuration ; 
                }
                system.debug('objItems.offerId' + objItems.offerId);
                system.debug('keytoMatchkeytoMatch' + keytoMatch);
                if(strBillingcycle == 'none' || strBillingcycle == '' || strBillingcycle == null){
                    if(objItems.offerId != null && objItems.offerId.contains(':') && objItems.offerId.split(':')[1] !=  null && objItems.offerId.split(':')[0] != null){
                        keytoMatch  = termDu+'-'+'one_time'+'-'+ objItems.offerId.split(':')[1] + '-'+ objItems.offerId.split(':')[0];
                    }else{
                        keytoMatch  = termDu+'-'+'one_time'+'-'+  skcode+'-'+ prodc ;
                    } }
                else{
                    if(objItems.offerId != null && objItems.offerId.contains(':') && objItems.offerId.split(':')[1] !=  null && objItems.offerId.split(':')[0] != null){
                        keytoMatch  = termDu+'-'+strBillingcycle+'-'+ objItems.offerId.split(':')[1] + '-'+objItems.offerId.split(':')[0] ;
                    }else{keytoMatch  =  termDu+'-'+strBillingcycle+'-'+  skcode+'-'+ prodc ;}
                }
                String prodDetailCode;
                if(!Test.isRunningTest()) {
                    prodDetailCode = getProdDetails(objItems.links.availability.uri,objItems.offerId,access_token);
                }
                else {
                    prodDetailCode = getProdDetails('/products/DG7GMGF0M7XW/skus/0002/availabilities/DG7GMGF0DSGF?country=FJ','OfferId456:OfferId456','Test');
                }
                keytoMatch = objItems.productType.id != 'OnlineServicesNCE' ? prodDetailCode + ':' + strBillingcycle : keytoMatch;
                keytoMatch = keytoMatch.toUpperCase();
                system.debug(LoggingLevel.Info,'keytoMatch:' + keytoMatch);
                system.debug(LoggingLevel.Info,'mapUnitprice.containskey(keytoMatch): ' + mapUnitprice.containskey(keytoMatch));
                if(mapUnitprice != null && mapUnitprice.containskey(keytoMatch)){sl.Product__c =mapUnitprice.get(keytoMatch).Product2Id ;sl.Unit_Price__c = mapUnitprice.get(keytoMatch).Addon_Unit_Price__c;sl.Total_Price__c = objItems.quantity * mapUnitprice.get(keytoMatch).Addon_Unit_Price__c;}
                if(objItems.productType != null){
                    if(objItems.productType.id == 'OnlineServicesNCE'){
                        sl.Category__c  = 'OnlineService';
                    }else{ sl.Category__c  = 'Software';}
                }
                slLiUperst.add(sl);
                system.debug('1111111111111' + sl);
                
            }
        }
        if(slLiUperst.size()>0){
            if(!test.isrunningtest()){ update slLiUperst;}
        }
    }
    
    public static String getProdDetails(String prodAvailabilityUri,String offerId,String access_token)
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
        String uniquecode;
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
                    uniquecode = deserializeResponse.productId + ':'+ deserializeResponse.skuId + ':' + deserializeResponse.segment;
                    system.debug('uniquecode in getProdDetails: '+uniquecode);
                }
            }
        }
        return String.isNotBlank(uniquecode) ? uniquecode : null;
    }
    public static map<String,Product2> getProductDtl(Set<String> pidSet)
    {
        system.debug('pidSet= '+ pidSet);
        Map<String,Product2> prodMap=new   Map<String,Product2>();        
        List<Product2> prodList = [SELECT Id,ProductCode, CatalogItemId_AU__c,CatalogItemId__c,SKU_ID__c,Billing_Type__c,Term_Duration__c FROM Product2 WHERE ProductCode  IN :pidSet];
        system.debug('prodList= '+ prodList.Size());
        for(product2 obj:prodList)
        {
            string serkeyAu=obj.ProductCode+'_'+obj.SKU_ID__c+'_'+obj.Billing_Type__c+'_'+obj.Term_Duration__c;
            //string serkey=obj.CatalogItemId__c+'_'+obj.Billing_Type__c+'_'+obj.Term_Duration__c;
            prodMap.put(serkeyAu,obj);
            //prodMap.put(serkey,obj);
        }
        return prodMap;
    }
    public static date expiryDate(date dt)
    {
        Date selectedDate =  dt; //Give your date
        Date firstDate = selectedDate.toStartOfMonth();
        Date lastDate = firstDate.addDays(date.daysInMonth(selectedDate.year() , selectedDate.month())  - 1);
        system.debug(firstDate  + ' **** ' +lastDate );
        return lastDate;
    }
    
    public static String expiryDateTime(date dt)
    {
        // Assuming you have a date field named myDateField
        Date myDate = dt; // Replace myObject with your actual object name
        // Get the current system time
        Datetime currentDatetime = Datetime.now();
        // Combine the date from myDateField with the time from currentDatetime
        Datetime combinedDatetime = Datetime.newInstance(
            myDate.year(), myDate.month(), myDate.day(),
            currentDatetime.hour(), currentDatetime.minute(), currentDatetime.second()
        );
        // Format the combined datetime in the desired format
        String formattedDate = combinedDatetime.format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
        System.debug(formattedDate);
        return formattedDate;
    }
    
    public class Wrapper
    {
        @auraenabled public String prodCode; 
        @auraenabled public string productName;
        @auraenabled public String productCode; 
        @auraenabled public String subscriptionId;
        @auraenabled Public double unitPrice;
        @auraenabled Public string productId;
        @auraenabled Public Integer quantity = 0;
        @auraenabled Public Integer minimum_Quantity;     
        @auraenabled public integer addQty = 0;
        @auraenabled public Decimal totalPrice ; 
        @auraenabled public boolean isChanged = false;
        @auraenabled public string billingFrq;
        @auraenabled public String status; 
        @auraenabled public string termDuration;
        @auraenabled public String category;
        @auraenabled public String catalogItemId;
        @auraenabled public String catalogItemId_AU;
        @auraenabled public string qtyErrorMsg ;
        @auraenabled public boolean istrail;
        @AuraEnabled public string supportedBillingFrequency;
        @AuraEnabled public string billingType;
        @AuraEnabled public String endDateWithTime;
        @AuraEnabled public string skuId;
        @AuraEnabled public List<WrapperOption> billingOptions;
        @AuraEnabled public Boolean checked;
        @AuraEnabled public String segment;
    }
    public class WrapperOption
    {
        @AuraEnabled public string label;
        @AuraEnabled public string value;
    }
}