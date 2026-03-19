public class getPriceListMS_AU  implements Queueable ,Database.AllowsCallouts  {
    
    public static string recordtype = 'Microsoft';
    public static string  gsRecordTypeID = Schema.getGlobalDescribe().get('Product2').getDescribe().getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
    public static string  pbRecordTypeID = Schema.getGlobalDescribe().get('PriceBook2').getDescribe().getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
    public string access_token;
    public String className = 'getPriceListMS_AU';
    public getPriceListMS_AU(string access_token){
        this.access_token =  access_token;
    }
    public void execute(QueueableContext context){
        Map<String,Product2> prodList = new Map<String,Product2>();
        string contents;
        Blob contentFile;
        String[] filelines = new String[]{};
            string market = 'AU';
        string family ='software';
        String endpoint ='https://api.partner.microsoft.com/v1.0/sales/pricesheets(Market=\'' + string.escapesingleQuotes(market)+'\''+',PricesheetView=\'' + string.escapesingleQuotes(family)+'\''+')/$value';
        system.debug('endpoint' +  endpoint);
        try{
            map<string,Product2> pMap= new map<string,Product2>();
            for(product2 p :[select id,Family,Term_Duration__c,ProductCode,Price_Type__c,Product_Unique_Code_With_Duration__c,Product_Unique_Code__c from Product2 where recordtypeid=: gsRecordTypeID  and family ='software']){
                if(p.Product_Unique_Code_With_Duration__c != null){
                    pMap.put(p.Product_Unique_Code_With_Duration__c,p);
                }
            }
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod('GET');
            request.setTimeout(120000);
            request.setHeader('Authorization','Bearer '+access_token);         
            request.setHeader('Content-Type', 'text/csv');
            //request.setHeader('Content-Length', '1');
            //request.setbody('{"CompanyProfile": {"Domain": "Vooegapigirikon26.onmicrosoft.com"},"billingProfile": {"email": "rohit.dua@informa.com","culture": "en-AU","language": "en","companyName": "Girikon","defaultAddress": {"country": "AU","region": "delhi","city": "delhi","state": "delhi","addressLine1": "ROhini","postalCode": "1234","firstName": "rohit1","lastName": "duaapihit","phoneNumber": "8588007709"}}}');
            HttpResponse response = http.send(request);
            // Parse the JSON response
            if (response.getStatusCode() == 200) {
                CsvParser obj = new CsvParser();
                List<Map<String, String>> ListOfValues = obj.parseCsv(response.getBody(),className);
                for(Map<String, String> mappedValues : ListOfValues) {
                    String productCode = mappedValues.get('ProductId');
                    String skuCode = mappedValues.get('SkuId');
                    String billingCycle = mappedValues.get('BillingPlan') == 'OneTime' ? 'one_time':mappedValues.get('BillingPlan');
                    String termDuration = String.isBlank(mappedValues.get('TermDuration')) ? 'ONE TIME' : mappedValues.get('TermDuration');
                    String segment = mappedValues.get('Segment') == 'Charity' ? 'nonprofit' : mappedValues.get('Segment');
                    String uniqueCode = (productCode +':'+ skuCode +':'+ billingCycle +':'+ termDuration +':'+ segment).toUpperCase();
                    if(pMap.containskey(uniqueCode) ){
                        if( pMap.get(uniqueCode).Product_Unique_Code_With_Duration__c == uniqueCode){
                            Product2  prod =  new Product2(Id=pMap.get(uniqueCode).id);
                            prod.Unit_Price__c = mappedValues.get('UnitPrice') != null ? Decimal.valueOf(mappedValues.get('UnitPrice')) : 0;
                            prod.ERP_Price__c = mappedValues.get('ERP') != null ? Decimal.valueOf(mappedValues.get('ERP')) : 0;
                            prodList.put(prod.id,prod);
                        }
                    } 
                }
                system.debug('map Size: '+prodList.size());
                if(!prodList.isEmpty()) {
                    UPDATE prodList.values();
                    //PriceBookHandler.fetchPrices(prodList);
                }
                if(Test.isRunningTest()) {
                    THROW new getPriceListMS_AUException('Testing!');
                }
            }
            else {
                THROW new getPriceListMS_AUException('Request Failed!! Status Code: ' +response.getStatusCode() + 
                                                         'Status: ' + response.getStatus() +
                                                         'Body: ' + response.getBody());
            }
        }
        catch(Exception e) {
            String error = '<br>Exception: '+e.getMessage()
                +'<br> Line: '+e.getLineNumber()
                +'<br> Cause: '+e.getCause()
                +'<br> Stack trace: '+e.getStackTraceString();
            String mailBody = '<h3>Below are the errors:</h3><br>'+error;
            if(String.isNotEmpty(error)) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                String[] toAddresses = new String[] {'sourav.thapliyal@girikon.com'};
                    mail.setToAddresses(toAddresses);
                mail.setSubject('Error Logs for getPriceListMS_AU Batch');
                mail.setHTMLBody(mailBody);
                Messaging.SendEmailResult[] results = Messaging.sendEmail(
                    new Messaging.SingleEmailMessage[] { mail });
                
            }
        }
    }
    
    public class getPriceListMS_AUException extends Exception {
        
    }
    /*public void execute1(QueueableContext context){
        string contents;
        Blob contentFile;
        String[] filelines = new String[]{};
            string market = 'AU';
        string family ='software';
        String endpoint ='https://api.partner.microsoft.com/v1.0/sales/pricesheets(Market=\'' + string.escapesingleQuotes(market)+'\''+',PricesheetView=\'' + string.escapesingleQuotes(family)+'\''+')/$value';
        system.debug('endpoint' +  endpoint);
        try{
            map<string,Product2> pMap= new map<string,Product2>();
            for(product2 p :[select id,Family,Term_Duration__c,ProductCode,Price_Type__c,Product_Unique_Code_With_Duration__c,Product_Unique_Code__c from Product2 where recordtypeid=: gsRecordTypeID  and family ='software']){
                if(p.Product_Unique_Code_With_Duration__c != null){
                    pMap.put(p.Product_Unique_Code_With_Duration__c,p);
                }
            }
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod('GET');
            request.setTimeout(120000);
            request.setHeader('Authorization','Bearer '+access_token);         
            request.setHeader('Content-Type', 'text/csv');
            //request.setHeader('Content-Length', '1');
            //request.setbody('{"CompanyProfile": {"Domain": "Vooegapigirikon26.onmicrosoft.com"},"billingProfile": {"email": "rohit.dua@informa.com","culture": "en-AU","language": "en","companyName": "Girikon","defaultAddress": {"country": "AU","region": "delhi","city": "delhi","state": "delhi","addressLine1": "ROhini","postalCode": "1234","firstName": "rohit1","lastName": "duaapihit","phoneNumber": "8588007709"}}}');
            HttpResponse response = http.send(request);
            // Parse the JSON response
            if (response.getStatusCode() == 200) {
                System.debug('The status code returned was not expected: ' +
                             response.getStatusCode() + ' ' + response.getStatus() + '' + response.getBody());
                blob b =  response.getBodyAsBlob();
                contents =blobToString( b,'ISO-8859-1');
                system.debug('test');          
                map<string,Product2> pList =  new map<string,product2>();
                List<List<String>> allFields = new List<List<String>>();
                
                contents = contents.replaceAll(',"""',',"DBLQT').replaceall('""",','DBLQT",');
                contents = contents.replace('""','DBLQT');
                //windows case - replace all carriage + new line character to just new line character
                contents = contents.replace('\r\n','\n');
                //now replace all return char to new line character
                contents = contents.replace('\r','\n');
                // we are not attempting to handle fields with a newline inside of them
                // so, split on newline to get the spreadsheet rows
                List<String> lines = new List<String>();
                try {
                    //lines = contents.split('\n');
                    lines = safeSplit(contents, '\n');
                } catch (System.ListException e) {
                    System.debug('Limits exceeded?' + e.getMessage());
                }
                Integer num = 0;
                
                for(String line : lines) {
                    // check for blank CSV lines (only commas)
                    if (line.replace(',','').trim().length() == 0) break;          
                    List<String> fields = line.split(',');  
                    List<String> cleanFields = new List<String>();
                    String compositeField;
                    Boolean makeCompositeField = false;
                    for(String field : fields) {
                        if (field.startsWith('"') && field.endsWith('"')) {
                            cleanFields.add(field.replace('DBLQT','"').trim());
                        } else if (field.startsWith('"')) {
                            makeCompositeField = true;
                            compositeField = field;
                        } else if (field.endsWith('"')) {
                            compositeField += ',' + field;
                            cleanFields.add(compositeField.replace('DBLQT','"').trim());
                            makeCompositeField = false;
                        } else if (makeCompositeField) {
                            compositeField +=  ',' + field;
                        } else {
                            cleanFields.add(field.replace('DBLQT','"').trim());
                        }
                    }                   
                    allFields.add(cleanFields);
                }//for
                allFields.remove(0);
                for(list<string> pi : allFields){
                    system.debug('pi[7]' + pi[7]);
                    system.debug('pi[6]' + pi[6]);
                    system.debug('pi[2]' + pi[2]);
                    system.debug('pi[1]' + pi[1]);
                    //for (integer i=1;i<pi.size();i++){
                    system.debug('pA' + pi[7]);
                    string uniquekey=   pi[1].replace('"','')+':' +pi[2].replace('"','') + ':' + pi[18].replace('"','').toLowerCase();
                    /*if(pi[7].replace('"','') != null && pi[7].replace('"','') != ''){
uniquekey =  pi[1].replace('"','')+':' +pi[2].replace('"','')+':'+ pi[6].replace('"','')+':' + pi[7].replace('"','') ;
}else{
uniquekey =  pi[1].replace('"','')+':' +pi[2].replace('"','')+':'+ pi[6].replace('"','');
}
if(pi[6].replace('"','') !=null && pi[6].replace('"','') != ''){
uniquekey =  pi[1].replace('"','')+':' +pi[2].replace('"','')+':'+ pi[6].replace('"','');
}else{
uniquekey =  pi[1].replace('"','')+':' +pi[2].replace('"','');
}
                    system.debug('uniquekey' + uniquekey);
                    system.debug('pMappMap' + pMap);    
                    system.debug('pMap.containskey(uniquekey)' + pMap.containskey(uniquekey));    
                    // system.debug('pMap.get(uniquekey).Product_Unique_Code__c' + pMap.get(uniquekey).Product_Unique_Code__c);                             
                    
                    if(pMap.containskey(uniquekey) ){
                        if( pMap.get(uniquekey).Product_Unique_Code_With_Duration__c == uniquekey && !pList.containskey(pMap.get(uniquekey).id)){
                            
                            system.debug('inputvalues0' + pi[8]);
                            Product2  p =  new Product2();
                            p.Id =pMap.get(uniquekey).id;
                            p.Unit_Price__c = decimal.valueof(pi[11].replace('"',''));
                            p.ERP_Price__c = decimal.valueof(pi[17].replace('"',''));
                            pList.put(p.id,p);
                        }//if
                        //}
                    }//if                                    
                }//for
                
                system.debug('pList' + pList.size());
                system.debug('pList1111' + pList);
                if(!pList.isEmpty()){
                    update pList.values();
                    //Pricebook and price book entry logic method call
                    PriceBookHandler.fetchPrices(pList);
                }            
            }//if resp
            else {
                System.debug(response.getBody());
            }
        }catch(Exception ex){
            system.debug('=====exception price class==='+ex.getMessage());
        }
    }
    
    /*public static void fetchPrices(Map<string,Product2> mapProducts){

//First Create PriceBook Master ERP and Master Unit 
PriceBookHandler.createMasterPB();


String masterERPPBId = [Select Id, name From Pricebook2 Where IsActive = true and Name = 'Master ERP PriceBook' limit 1].ID;
String stdPBId = [Select Id, name From Pricebook2 Where IsActive = true and Name = 'Standard Price Book' limit 1].ID;
String masterUnitPBId = [Select Id, name From Pricebook2 Where IsActive = true and Name = 'Master Unit PriceBook' limit 1].ID;

List<Pricebookentry> lstStdPB = new List<Pricebookentry>();
List<Pricebookentry> listPricebookentries = new List<Pricebookentry>();

List<PricebookEntry> lstStdExistingPB = [Select Id, name, UnitPrice, Product2Id, Pricebook2Id, Pricebook2.IsStandard From PricebookEntry
Where Product2Id IN: mapProducts.keyset() and Pricebook2Id =: stdPBId and IsActive = true];

system.debug('=lstStdExistingPB='+lstStdExistingPB);                               
// if Entry for Standard not present then insert 
if(lstStdExistingPB.isEmpty()){        
for(Product2 objP : mapProducts.values()){
PricebookEntry objPricebookentry = new PricebookEntry();
objPricebookentry.Pricebook2Id = stdPBId;
objPricebookentry.Product2Id = objP.Id;
objPricebookentry.UnitPrice = 0;
objPricebookentry.IsActive = true;
lstStdPB.add(objPricebookentry); 
}
system.debug('=if std======lstStdPB =='+lstStdPB );
}

List<PricebookEntry> lstPB = [Select Id, name, UnitPrice, Product2Id, Pricebook2Id, Pricebook2.IsStandard From PricebookEntry
Where Product2Id IN: mapProducts.keyset() 
and (Pricebook2Id = :masterERPPBId OR  Pricebook2Id =:masterUnitPBId) and IsActive = true];
system.debug('=======lstPB =='+lstPB );

if(lstPB.isEmpty()){
//Insert
for(Product2 objmasterP : mapProducts.values()){
//Mster ERP PB
PricebookEntry objERPPB = new PricebookEntry();
objERPPB.Pricebook2Id = masterERPPBId;
objERPPB.Product2Id = objmasterP.Id;
objERPPB.UnitPrice = objmasterP.ERP_Price__c;
objERPPB.IsActive = true;
objERPPB.Product_Family__c = 'software';          
listPricebookentries.add(objERPPB);
//Master Unit PB
PricebookEntry objunitPB = new PricebookEntry();
objunitPB.Pricebook2Id = masterUnitPBId;
objunitPB.Product2Id = objmasterP.Id;
objunitPB.UnitPrice = objmasterP.Unit_Price__c;
objunitPB.IsActive = true;
objunitPB.Product_Family__c = 'software';                   
listPricebookentries.add(objunitPB);            
}//for 
system.debug('listPricebookentries if====' + listPricebookentries.size() +'=='+listPricebookentries);

}
else{
//update
for(PricebookEntry objPBEntry : lstPB){
if(objPBEntry.Pricebook2Id == masterERPPBId){
PricebookEntry objPricebookentry = new PricebookEntry();
objPricebookentry.Id = objPBEntry.ID;
objPricebookentry.UnitPrice = mapProducts.get(objPBEntry.Product2Id).ERP_Price__c;
listPricebookentries.add(objPricebookentry);
}
else if(objPBEntry.Pricebook2Id == masterUnitPBId){
PricebookEntry objPricebookentry = new PricebookEntry();
objPricebookentry.Id = objPBEntry.ID;
objPricebookentry.UnitPrice = mapProducts.get(objPBEntry.Product2Id).Unit_Price__c;
listPricebookentries.add(objPricebookentry);
}
}//for 
system.debug('listPricebookentries else====' + listPricebookentries.size() +'=='+listPricebookentries);
}                        
system.debug('End====' + listPricebookentries.size() +'=='+lstStdPB.size());
if(!lstStdPB.isEmpty()){
insert lstStdPB;
}
if(!listPricebookentries.isEmpty()){
upsert listPricebookentries;
}
}*/
    
    
    /**
This function convers the input CSV file in BLOB format into a string
@param input    Blob data representing correct string in @inCharset encoding
@param inCharset    encoding of the Blob data (for example 'ISO 8859-1')

    public static String blobToString(Blob input, String inCharset){
        String hex = EncodingUtil.convertToHex(input);
        System.assertEquals(0, hex.length() & 1);
        final Integer bytesCount = hex.length() >> 1;
        String[] bytes = new String[bytesCount];
        for(Integer i = 0; i < bytesCount; ++i)
            bytes[i] =  hex.mid(i << 1, 2);
        return EncodingUtil.urlDecode('%' + String.join(bytes, '%'), inCharset);
    } 
    
    public static List<String> safeSplit(String inStr, String delim){
        Integer regexFindLimit = 100;
        Integer regexFindCount = 0;
        List<String> output = new List<String>();
        Matcher m = Pattern.compile(delim).matcher(inStr);
        Integer lastEnd = 0;
        while(!m.hitEnd()){
            while(regexFindCount < regexFindLimit && !m.hitEnd()){
                if(m.find()){
                    output.add(inStr.substring(lastEnd, m.start()));  
                    lastEnd = m.end();
                }else{
                    output.add(inStr.substring(lastEnd));
                    lastEnd = inStr.length();
                }           
                regexFindCount++;
            }
            m.reset(inStr);        
            m.region(lastEnd, m.regionEnd());       
            regexFindCount = 0;
        } 
        return output;
    } */     
}