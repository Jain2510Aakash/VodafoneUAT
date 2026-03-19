@isTest
public class GetProductMsHttpCalloutMock implements HttpCalloutMock {
    Public string jsonBody = '';
    Public Integer statusCode=200;

    Public GetProductMsHttpCalloutMock(){
        this.jsonBody = '{ "totalCount": 1, "items": [ { "dynamicAttributes": { "isMicrosoftProduct": true, "duration": "1Year", "licenseType": "Cloud", "isAddon": true, "conversionTransferInstructions": [ { "transferToBigId": "DG7GMGF0D5SL:0006", "transferTiming": "Scheduled" } ] }, "supportedBillingCycles": [ "annual", "monthly" ], "title": "ItemName", "id": "DG7GMGF0CZMR", "productId": "DG7GMGF0D5SL", "skuId": "0006", "catalogItemId": "DG7GMGF0D5SL:0006:DG7GMGF0CZMR", "defaultCurrency": { "code": "AUD", "symbol": "$" }, "segment": "commercial", "country": "AU", "isPurchasable": true, "isRenewable": true, "renewalInstructions": [ { "applicableTermIds": [ "ah6c6otn9oko" ], "renewalOptions": [ { "renewToId": "DG7GMGF0D5SL:0006", "isAutoRenewable": true } ] }, { "applicableTermIds": [ "gmxr7cz58x7o" ], "renewalOptions": [ { "renewToId": "DG7GMGF0D5SL:0006", "isAutoRenewable": true } ] } ], "terms": [ { "id": "ah6c6otn9oko", "duration": "P1Y", "description": "One-Year commitment for monthly/yearly billing", "billingCycle": "Annual", "cancellationPolicies": [ {} ] }, { "id": "gmxr7cz58x7o", "duration": "P1Y", "description": "One-Year commitment for monthly/yearly billing", "billingCycle": "Monthly", "cancellationPolicies": [ {} ] } ], "links": { "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities/DG7GMGF0CZMR?country=AU", "method": "GET", "headers": [] } }, "product": { "id": "DG7GMGF0D5SL", "title": "Windows Rights Management Services CAL 2022", "description": "A Client Access License (CAL) is required for each user or device that accesses the server software.", "productType": { "id": "Software", "displayName": "Software" }, "isMicrosoftProduct": true, "publisherName": "Microsoft", "links": { "skus": { "uri": "/products/DG7GMGF0D5SL/skus?country=AU", "method": "GET", "headers": [] }, "self": { "uri": "/products/DG7GMGF0D5SL?country=AU", "method": "GET", "headers": [] } } }, "sku": { "id": "0006", "productId": "DG7GMGF0D5SL", "title": "Windows Server 2022 RMS CAL - 1 Device CAL - 1 year", "description": "A Rights Management Services (RMS) Client Access License (CAL) and a Windows Server Client Access License (CAL) is required for each user or device that accesses the Rights Management Services software.  Please purchase the appropriate number of user or device CALs for each user or device that accesses the Rights Management Services software.  This is a one-year subscription to an RMS device CAL.", "minimumQuantity": 1, "maximumQuantity": 2147483647, "isTrial": false, "supportedBillingCycles": [ "annual", "monthly" ], "purchasePrerequisites": [ "MicrosoftCloudAgreement" ], "inventoryVariables": [], "provisioningVariables": [], "actions": [ "Refund" ], "dynamicAttributes": { "isMicrosoftProduct": true, "duration": "1Year", "licenseType": "Cloud", "isAddon": true, "conversionTransferInstructions": [ { "transferToBigId": "DG7GMGF0D5SL:0006", "transferTiming": "Scheduled" } ] }, "links": { "availabilities": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities?country=AU", "method": "GET", "headers": [] }, "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006?country=AU", "method": "GET", "headers": [] } } } } ], "links": { "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities?country=AU", "method": "GET", "headers": [] } }, "attributes": { "objectType": "Collection" } }';
        this.statusCode = 200;
    }
    Public GetProductMsHttpCalloutMock(String body){
        this.jsonBody = body;
    }
    Public GetProductMsHttpCalloutMock(String body,Integer code){
        this.jsonBody = body;
        this.statusCode = code;
    }
    Public HTTPResponse respond(HTTPRequest req) {
        HTTPResponse res = new HTTPResponse();
        res.setHeader('Content-Type', 'application/json');
        System.debug('this.jsonBodythis.jsonBody'+this.jsonBody);
        String jsonResponse = this.jsonBody;
       res.setBody(jsonResponse);
        // res.setBody('{"items": [{"id": "CFQ7TTC0HL8Z", "title": "Sample Product"}]}');
        res.setStatusCode(this.statusCode);
        //res.setBody('{"totalCount": 18, "items": [{"id": "64ccd984-a014-4fa0-b5e6-7f9a952ffd9e", "companyProfile": {"tenantId": "64ccd984-a014-4fa0-b5e6-7f9a952ffd9e", "domain": "sahilGriikon1237.onmicrosoft.com", "companyName": "Girikon Pvt", "links": {"self": {"uri": "/customers/64ccd984-a014-4fa0-b5e6-7f9a952ffd9e/profiles/company", "method": "GET", "headers": []}}, "attributes": {"objectType": "CustomerCompanyProfile"}}, "relationshipToPartner": "reseller", "links": {"self": {"uri": "/customers/64ccd984-a014-4fa0-b5e6-7f9a952ffd9e", "method": "GET", "headers": []}}, "attributes": {"objectType": "Customer"}}], "links": {"self": {"uri": "/customers", "method": "GET", "headers": []}}, "attributes": {"objectType": "Collection"}}');
        return res;
    }
}