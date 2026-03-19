public class GetProductMS {
 
    Public static void getProducts(){
        //public string family ='service';
        String gsRecordTypeID = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
        String endpoint = MS_Constants.ENDPOINTURL_CUST +'/'+MS_Constants.TENANTID+'/products?targetView=OnlineServices';
        //public String query = 'Select ID,Family,ProductCode from Product2 '; //where Family = \'' + string.escapesingleQuotes(family)+'\'';
       
        list<Product2>pList = new list<Product2>();
        map<string,Product2> pMap= new map<string,Product2>();
        for(product2 p :[Select ID,Family,ProductCode from Product2 where Family =:MS_Constants.FAMILY_ONLINESERVICE]){
            pMap.put(p.ProductCode,p);
        }
        string access_token = getAccesstoken.GetaccessTokenCallout();
        system.debug('access_token' + access_token);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod(MS_Constants.METHOD_GET);
        request.setTimeout(120000);
        request.setHeader('Authorization','Bearer '+access_token); 
        request.setHeader(MS_Constants.CONTENTTYPE, 'contentType');
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() != 201) {
            System.debug('The status code returned was not expected: ' +
                         response.getStatusCode() + ' ' + response.getStatus() + '' + response.getBody());
            getProductWrapper deserializeResponse = getProductWrapper.parse(response.getBody());//,getCustomerWrapper.parse.class);
            //system.debug('deserializeResponsedeserializeResponse' + deserializeResponse.itemlinks.sku);
     for(getProductWrapper.cls_items i:deserializeResponse.items){
      
                if(!pMap.containskey(i.id)){
                    Product2  p =  new Product2();
                    p.Name = i.title;
                    p.Family = MS_Constants.FAMILY_ONLINESERVICE;
                    p.ProductCode = i.id;
                    p.Description = i.description;
                    p.recordtypeid= gsRecordTypeID;
                    pList.add(p);
                }
            }
            if(pList.size()>0){
                insert pList;
            }
        }
    }
}