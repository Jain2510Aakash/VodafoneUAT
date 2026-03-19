@isTest
private class CheckProductMsAvaBatchSoftwareTest {    
    @testSetup
    public Static void checkProductTestSetup(){
        string gsRecordTypeID = Schema.getGlobalDescribe().get('Product2').getDescribe().getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
        Product2 product1 = new Product2(
            Name = 'Test Product 1',
            RecordTypeId = gsRecordTypeID,
            Price_Type__c = 'Monthly',
            SKU_ID__c = '0006',
            ProductCode = 'DG7GMGF0D5SL',
            Family = 'software',
            Product_Unique_Code__c ='DG7GMGF0D5SL:0006'
        );
        insert product1;
        
        Product2 productObj2 = new Product2(
            Name = 'Test Product 1',
            RecordTypeId = gsRecordTypeID,
            Price_Type__c = 'Monthly',
            SKU_ID__c = '0006',
            ProductCode = 'DG7GMGF0D5SL',
            Family = 'software',
            Product_Unique_Code__c ='DG7GMGF0D5SL:0006',
            Product_Unique_Code_With_Duration__c = 'DG7GMGF0D5SL:0006:ONE_TIME:ONE TIME:NONPROFIT'
        );
        insert productObj2;
    }
    @isTest
    static void testExecute() {                
        ProductAvaibilitesWrapper.Terms terms3 = new ProductAvaibilitesWrapper.Terms();
        terms3.id = '67ygct658s7rrb8';
        terms3.billingCycle = 'japan';
        terms3.description = 'for Test class';
        List<ProductAvaibilitesWrapper.Terms> termList1 = new List<ProductAvaibilitesWrapper.Terms>{terms3};                        
            // Add other necessary test data for Product2, if required
            Test.setMock(HttpCalloutMock.class, new GetProductMsHttpCalloutMock('{ "totalCount": 1, "items": [ { "id": "DG7GMGF0CZMR", "productId": "DG7GMGF0D5SL", "skuId": "0006", "catalogItemId": "DG7GMGF0D5SL:0006:DG7GMGF0CZMR", "defaultCurrency": { "code": "AUD", "symbol": "$" }, "segment": "commercial", "country": "AU", "isPurchasable": true, "isRenewable": true, "renewalInstructions": [ { "applicableTermIds": [ "ah6c6otn9oko" ], "renewalOptions": [ { "renewToId": "DG7GMGF0D5SL:0006", "isAutoRenewable": true } ] }, { "applicableTermIds": [ "gmxr7cz58x7o" ], "renewalOptions": [ { "renewToId": "DG7GMGF0D5SL:0006", "isAutoRenewable": true } ] } ], "links": { "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities/DG7GMGF0CZMR?country=AU", "method": "GET", "headers": [] } }, "product": { "id": "DG7GMGF0D5SL", "title": "Windows Rights Management Services CAL 2022", "description": "A Client Access License (CAL) is required for each user or device that accesses the server software.", "productType": { "id": "Software", "displayName": "Software" }, "isMicrosoftProduct": true, "publisherName": "Microsoft", "links": { "skus": { "uri": "/products/DG7GMGF0D5SL/skus?country=AU", "method": "GET", "headers": [] }, "self": { "uri": "/products/DG7GMGF0D5SL?country=AU", "method": "GET", "headers": [] } } }, "sku": { "id": "0006", "productId": "DG7GMGF0D5SL", "title": "Windows Server 2022 RMS CAL - 1 Device CAL - 1 year", "description": "A Rights Management Services (RMS) Client Access License (CAL) and a Windows Server Client Access License (CAL) is required for each user or device that accesses the Rights Management Services software.  Please purchase the appropriate number of user or device CALs for each user or device that accesses the Rights Management Services software.  This is a one-year subscription to an RMS device CAL.", "minimumQuantity": 1, "maximumQuantity": 2147483647, "isTrial": false, "supportedBillingCycles": ["one_time" ], "purchasePrerequisites": [ "MicrosoftCloudAgreement" ], "inventoryVariables": [], "provisioningVariables": [], "actions": [ "Refund" ], "dynamicAttributes": { "isMicrosoftProduct": true, "duration": "1Year", "licenseType": "Cloud", "conversionTransferInstructions": [ { "transferToBigId": "DG7GMGF0D5SL:0006", "transferTiming": "Scheduled" } ] }, "links": { "availabilities": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities?country=AU", "method": "GET", "headers": [] }, "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006?country=AU", "method": "GET", "headers": [] } } } } ], "links": { "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities?country=AU", "method": "GET", "headers": [] } }, "attributes": { "objectType": "Collection" } }'));
        Test.startTest();
        CheckProductMsAvaBatchSoftware batchInstance = new CheckProductMsAvaBatchSoftware('your_access_token_here');
        Database.executeBatch(batchInstance);
        Test.stopTest();
    }
    @isTest
    static void testExecute1() {                
        ProductAvaibilitesWrapper.Terms terms3 = new ProductAvaibilitesWrapper.Terms();
        terms3.id = '67ygct658s7rrb8';
        terms3.billingCycle = 'japan';
        terms3.description = 'for Test class';
        List<ProductAvaibilitesWrapper.Terms> termList1 = new List<ProductAvaibilitesWrapper.Terms>{terms3};                        
            // Add other necessary test data for Product2, if required
            Test.setMock(HttpCalloutMock.class, new GetProductMsHttpCalloutMock('{ "totalCount": 1, "items": [ { "id": "DG7GMGF0CZMR", "productId": "DG7GMGF0D5SL", "skuId": "0006", "catalogItemId": "DG7GMGF0D5SL:0006:DG7GMGF0CZMR", "defaultCurrency": { "code": "AUD", "symbol": "$" }, "segment": "commercial", "country": "AU", "isPurchasable": true, "isRenewable": true, "renewalInstructions": [ { "applicableTermIds": [ "ah6c6otn9oko" ], "renewalOptions": [ { "renewToId": "DG7GMGF0D5SL:0006", "isAutoRenewable": true } ] }, { "applicableTermIds": [ "gmxr7cz58x7o" ], "renewalOptions": [ { "renewToId": "DG7GMGF0D5SL:0006", "isAutoRenewable": true } ] } ], "links": { "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities/DG7GMGF0CZMR?country=AU", "method": "GET", "headers": [] } }, "product": { "id": "DG7GMGF0D5SL", "title": "Windows Rights Management Services CAL 2022", "description": "A Client Access License (CAL) is required for each user or device that accesses the server software.", "productType": { "id": "Software", "displayName": "Software" }, "isMicrosoftProduct": true, "publisherName": "Microsoft", "links": { "skus": { "uri": "/products/DG7GMGF0D5SL/skus?country=AU", "method": "GET", "headers": [] }, "self": { "uri": "/products/DG7GMGF0D5SL?country=AU", "method": "GET", "headers": [] } } }, "sku": { "id": "0006", "productId": "DG7GMGF0D5SL", "title": "Windows Server 2022 RMS CAL - 1 Device CAL - 1 year", "description": "A Rights Management Services (RMS) Client Access License (CAL) and a Windows Server Client Access License (CAL) is required for each user or device that accesses the Rights Management Services software.  Please purchase the appropriate number of user or device CALs for each user or device that accesses the Rights Management Services software.  This is a one-year subscription to an RMS device CAL.", "minimumQuantity": 1, "maximumQuantity": 2147483647, "isTrial": false, "supportedBillingCycles": [ "annual", "monthly" ], "purchasePrerequisites": [ "MicrosoftCloudAgreement" ], "inventoryVariables": [], "provisioningVariables": [], "actions": [ "Refund" ], "dynamicAttributes": { "isMicrosoftProduct": true, "duration": "1Year", "licenseType": "Cloud", "conversionTransferInstructions": [ { "transferToBigId": "DG7GMGF0D5SL:0006", "transferTiming": "Scheduled" } ] }, "links": { "availabilities": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities?country=AU", "method": "GET", "headers": [] }, "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006?country=AU", "method": "GET", "headers": [] } } } } ], "links": { "self": { "uri": "/products/DG7GMGF0D5SL/skus/0006/availabilities?country=AU", "method": "GET", "headers": [] } }, "attributes": { "objectType": "Collection" } }'));
        Test.startTest();
        CheckProductMsAvaBatchSoftware batchInstance = new CheckProductMsAvaBatchSoftware('your_access_token_here');
        Database.executeBatch(batchInstance);
        Test.stopTest();
    }
}