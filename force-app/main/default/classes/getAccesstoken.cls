public class getAccesstoken {
    public static string GetaccessTokenCallout() {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(MS_Constants.MS_NAMEDCREDENTIAL);
        request.setMethod(MS_Constants.METHOD_POST);
        request.setHeader(MS_Constants.CONTENTTYPE, MS_Constants.CONTENTTYPE_VALUE);
        request.setBody(MS_Constants.ACCESSTKNBODY);
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() == 200) {
            //System.debug('The status code returned was not expected: ' +
                         //response.getStatusCode() + ' ' + response.getStatus() + '' + response.getBody());
            Map<String, Object> deserializeResponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            //system.debug('(string)deserializeResponse.get(' + (string)deserializeResponse.get('access_token'));
            return (string)deserializeResponse.get(MS_Constants.STR_ACCESSTOKEN);
        } else {
            //System.debug(response.getBody());            
            return  response.getbody();
        }
    }
}