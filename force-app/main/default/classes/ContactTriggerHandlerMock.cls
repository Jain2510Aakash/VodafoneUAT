@isTest
global class ContactTriggerHandlerMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        // Create a mock HTTP response
        HttpResponse res = new HttpResponse();
        res.setStatusCode(201);
        res.setBody('{"id": "test-customer-id", "userCredentials": {"userName": "test-username", "password": "test-password"}}');
        return res;
    }
}