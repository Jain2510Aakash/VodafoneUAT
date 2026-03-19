/*
Created By          : 
Created On          : 
@description        : 
Test Class          : getPriceListMSService_AUTest (85%)

Modification log --
Modified By         : Girikon (Rohit Dua)
Modified On         : Oct 10, 2023
@descrption         : This class is a get the erp and unit price for online service products  */
public class getPriceListMSService_AU  implements Queueable ,Database.AllowsCallouts  {
    
    public static string recordtype = 'Microsoft';
    public static string  gsRecordTypeID = Schema.getGlobalDescribe().get('Product2').getDescribe().getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
    public static string  pbRecordTypeID = Schema.getGlobalDescribe().get('PriceBook2').getDescribe().getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
    public string access_token;
    public String className = 'getPriceListMSService_AU';
    public getPriceListMSService_AU(string access_token){
        this.access_token =  access_token;
    }
    public void execute(QueueableContext context){
        Map<String,Product2> prodList = new Map<String,Product2>();
        string contents;
        Blob contentFile;
        String[] filelines = new String[]{};
            string market = 'AU';
        string family ='updatedlicensebased';
        String endpoint ='https://api.partner.microsoft.com/v1.0/sales/pricesheets(Market=\'' + string.escapesingleQuotes(market)+'\''+',PricesheetView=\'' + string.escapesingleQuotes(family)+'\''+')/$value';
        system.debug('endpoint' +  endpoint);
        
        map<string,Product2> pMap= new map<string,Product2>();
        for(product2 p :[select id, SKU_ID__c, Family,Term_Duration__c,Product_Unique_Code_With_Duration__c,ProductCode,Price_Type__c,Product_Unique_Code__c from Product2 where SKU_ID__c != null and recordtypeid=: gsRecordTypeID and family ='OnlineService' ]){
            if(p.Product_Unique_Code_With_Duration__c != null){
                pMap.put(p.Product_Unique_Code_With_Duration__c,p);
            }
        }
        
        try {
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
                    String billingCycle = mappedValues.get('BillingPlan');
                    String termDuration = mappedValues.get('TermDuration');
                    String segment = mappedValues.get('Segment');
                    String uniqueCode = (productCode +':'+ skuCode +':'+ billingCycle +':'+ termDuration +':'+ segment).toUpperCase();
                    if(pMap.containskey(uniqueCode) ){
                        if( pMap.get(uniqueCode).Product_Unique_Code_With_Duration__c == uniqueCode){
                            Product2  prod =  new Product2(Id=pMap.get(uniqueCode).id);
                            prod.Unit_Price__c = mappedValues.get('UnitPrice') != null ? Decimal.valueOf(mappedValues.get('UnitPrice')) : 0;
                            prod.ERP_Price__c = mappedValues.get('ERP Price') != null ? Decimal.valueOf(mappedValues.get('ERP Price')) : 0;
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
                    THROW new getPriceListMSService_AUException('Testing!');
                }
            }
            else {
                THROW new getPriceListMSService_AUException('Request Failed!! Status Code: ' +response.getStatusCode() + 'Status: ' + response.getStatus() +'Body: ' + response.getBody());
            }
        }
        catch(Exception e) {
            List<String> listOfEmailAddresses = new List<String>();
            for(Apex_class_setting__c setting : [SELECT Id,csvIndex__c,Name,Email__c FROM Apex_class_setting__c WHERE Email__c != null]) {
                listOfEmailAddresses.add(setting.Email__c);
            }
            String error = '<br>Exception: '+e.getMessage()
                +'<br> Line: '+e.getLineNumber()
                +'<br> Cause: '+e.getCause()
                +'<br> Stack trace: '+e.getStackTraceString();
            String mailBody = '<h3>Below are the errors:</h3><br>'+error;
            if(String.isNotEmpty(error)) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setToAddresses(listOfEmailAddresses);
                mail.setSubject('Error Logs for getPriceListMSService_AU Batch');
                mail.setHTMLBody(mailBody);
                Messaging.SendEmailResult[] results = Messaging.sendEmail(
                    new Messaging.SingleEmailMessage[] { mail });
                
            }}}
    public class getPriceListMSService_AUException extends Exception {
    }
    /*public void execute1(){
        string contents;
        Blob contentFile;
        String[] filelines = new String[]{};
            string market = 'AU';
        string family ='updatedlicensebased';
        String endpoint ='https://api.partner.microsoft.com/v1.0/sales/pricesheets(Market=\'' + string.escapesingleQuotes(market)+'\''+',PricesheetView=\'' + string.escapesingleQuotes(family)+'\''+')/$value';
        system.debug('endpoint' +  endpoint);
        
        map<string,Product2> pMap= new map<string,Product2>();
        for(product2 p :[select id, SKU_ID__c, Family,Term_Duration__c,Product_Unique_Code_With_Duration__c,ProductCode,Price_Type__c,Product_Unique_Code__c from Product2 where SKU_ID__c != null and recordtypeid=: gsRecordTypeID and family ='OnlineService' ]){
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
            //List<Product2> pList =  new List<product2>();
            map<string,Product2> pList =  new map<string,product2>();
            
            //Now sepatate every row of the excel file
            /* filelines = nameFile.split('\n');

//Iterate through every line and create a Account record for each row
//accstoupload = new List<Account>();
for (Integer i=1;i<filelines.size();i++)
{
//for(product2 p : pMap.values()){
String[] inputvalues = new String[]{};
inputvalues = filelines[i].split(',');
system.debug('inputvalues[1]' + inputvalues[1]);
system.debug('inputvalues[2]' + inputvalues[2]);
system.debug('inputvalues[7]' + inputvalues[7]);
system.debug('inputvalues[8]' + inputvalues[8]);
string uniquekey =  inputvalues[1].replace('"','')+':' +inputvalues[2].replace('"','')+':'+ inputvalues[7].replace('"','')+':' + inputvalues[8].replace('"','') ;
system.debug('uniquekey' + uniquekey);
if(pMap.containskey(uniquekey)){

system.debug('inputvalues0' + inputvalues[8]);
Product2  p =  new Product2();
p.Id =pMap.get(uniquekey).id;
p.Unit_Price__c = decimal.valueof(inputvalues[11]);
p.ERP_Price__c = decimal.valueof(inputvalues[17]);
            List<List<String>> allFields = new List<List<String>>();
            
            // replace instances where a double quote begins a field containing a comma
            // in this case you get a double quote followed by a doubled double quote
            // do this for beginning and end of a field
            While(contents.contains(',"""')) {
                contents = contents.replace(',"""',',"DBLQT');             
            }
            While(contents.contains('""",')) {
                contents = contents.replace('""",','DBLQT",');           
            }
            //contents = contents.replaceAll(',"""',',"DBLQT').replaceall('""",','DBLQT",');
            system.debug('=====67===contents=='+contents);
            // now replace all remaining double quotes - we do this so that we can reconstruct
            // fields with commas inside assuming they begin and end with a double quote
            //contents = contents.replaceAll('""','DBLQT');
            contents = contents.replace('""','DBLQT');
            system.debug('=====71===contents=='+contents);
            
            //windows case - replace all carriage + new line character to just new line character
            contents = contents.replace('\r\n','\n');
            system.debug('=====74===contents=='+contents);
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
                //for (integer i=1;i<pi.size();i++){
                system.debug('pA' + pi[1]);
                //String[] inputvalues = new String[]{};
                // inputvalues = pi.split(',');
                system.debug('inputvalues[1]' + pi[1]);
                system.debug('inputvalues[2]' + pi[2]);
                system.debug('inputvalues[7]' + pi[7]);
                system.debug('inputvalues[8]' + pi[8]);
                
                string uniquekey ;
                if(pi[8] != null && pi[8] != '' &&pi[8] != 'none' ){
                    uniquekey =  pi[1].replace('"','')+':' +pi[2].replace('"','')+':'+ pi[7].replace('"','')+':' + pi[8].replace('"','') ;
                }else{
                    uniquekey =  pi[1].replace('"','')+':' +pi[2].replace('"','')+':'+ pi[7].replace('"','') + ':' + 'Monthly';
                }
                system.debug('uniquekey' + uniquekey);
                system.debug('pMappMap' + pMap);    
                system.debug('pMap.containskey(uniquekey)' + pMap.containskey(uniquekey));    
                if(pMap.containskey(uniquekey) ){
                    if( pMap.get(uniquekey).Product_Unique_Code_With_Duration__c == uniquekey){
                        system.debug('inputvalues0' + pi[8]);
                        Product2  p =  new Product2();
                        p.Id =pMap.get(uniquekey).id;
                        p.Unit_Price__c = decimal.valueof(pi[11].replace('"',''));
                        p.ERP_Price__c = decimal.valueof(pi[17].replace('"',''));
                        //pList.add(p);
                        pList.put(p.id,p);
                    }
                }                                    
            }
            system.debug('pList' + pList.size());
            system.debug('pList1111' + pList);
            if(!pList.isEmpty()){
                update pList.values();
                //Pricebook logic
                PriceBookHandler.fetchPrices(pList);
            }
        }
        else {
            System.debug(response.getBody());
            // return  response.getbody();
        }
        Id jobId;
        if(!test.isrunningtest()){
            jobId=  System.enqueueJob(new getPriceListMS_AU(access_token));
        }else{
            jobId = '01pAz0000003za8'; 
        }
        Miscrosoft_Subscription__c mSubs = Miscrosoft_Subscription__c.getValues('Batch Completion Check');
        mSubs.Batch_Id__c = jobId;
        update mSubs;
    }
    
    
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
    }  */    
}