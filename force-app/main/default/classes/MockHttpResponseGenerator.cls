@isTest
public class MockHttpResponseGenerator implements HttpCalloutMock {
    public Integer statusCode ;
    public MockHttpResponseGenerator(){
        this.statusCode = 200;
    }
    public MockHttpResponseGenerator(Integer statusCode){
        this.statusCode = statusCode;
    }
    // Implement this interface method
    public HTTPResponse respond(HTTPRequest req) {
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        
        ProductAvaibilitesWrapper.Items item1 = new ProductAvaibilitesWrapper.Items();
        item1.id = '123';
        item1.productId = '456';
        item1.skuId = '789';
        item1.segment = 'Segment 1';
        item1.isPurchasable = true;
        item1.isRenewable = false;
        
        ProductAvaibilitesWrapper.Items item2 = new ProductAvaibilitesWrapper.Items();
        item2.id = '124';
        item2.productId = '457';
        item2.skuId = '790';
        item2.segment = 'Segment 1';
        item2.isPurchasable = false;
        item2.isRenewable = true;
        
        ProductAvaibilitesWrapper.Terms terms1 = new ProductAvaibilitesWrapper.Terms();
        terms1.id = '45567';
        terms1.duration = '12 months';
        terms1.description = 'Annual subscription';
        terms1.billingCycle = 'Monthly';
        
        item2.terms = new List<ProductAvaibilitesWrapper.Terms>{terms1};
		getProductWrapper.cls_items productItems = new getProductWrapper.cls_items();
         productItems.id = 'CFQ7TTC0HL8Z';
        productItems.title = '10-year audit log retention';
        productItems.description = 'To help meet more rigorous regulatory and internal compliance obligations or support longer running investigations, organizations can now add 10-year audit log retention to Advanced Audit. Once enabled, you can access the logs in the Microsoft 365 Compliance Center or through the Office 365 Management Activity API.';        
        productItems.publisherName = 'Microsoft Corporation';
        ProductAvaibilitesWrapper responseWrapper = new ProductAvaibilitesWrapper();
        responseWrapper.items = new List<ProductAvaibilitesWrapper.Items>{item1, item2};

        String jsonResp = JSON.serialize(responseWrapper);
        res.setBody(jsonResp);
        res.setStatusCode(statusCode);
        return res;
    }
}