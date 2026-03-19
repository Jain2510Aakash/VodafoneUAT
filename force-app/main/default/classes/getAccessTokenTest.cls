@isTest
private class getAccessTokenTest {
    @isTest
    static void testGetAccessTokenCallout() {
        // Create a mock HTTP response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        String result = getAccesstoken.GetaccessTokenCallout();
        Test.stopTest();

        // Perform assertions
        System.assertNotEquals(null, result, 'The access token should not be null');
        // Add more specific assertions based on the expected behavior of your method
    }

    // Mock HTTP callout
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setBody('{"token_type":"Bearer","expires_in":"3599","ext_expires_in":"0","expires_on":"1635296763","not_before":"1635292863","resource":"https://graph.windows.net","access_token":"mocked_access_token"}');
            res.setStatusCode(200);
            return res;
        }
    }
}