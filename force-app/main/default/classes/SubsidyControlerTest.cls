@isTest
private class SubsidyControlerTest {
    
    @testSetup
    static void makeData(){
        String recordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Vodafone').getRecordTypeId();
        
        Profile pf= [Select Id from profile where Name='System Administrator'];
        
        UserRole roleId=[select id,name,developername from userrole where developername='Team_Leaders_Closers'];
        
        String orgId=UserInfo.getOrganizationId(); 
        String dateString=String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','') ;
        Integer RandomId=Integer.valueOf(Math.rint(Math.random()*1000000)); 
        String uniqueName=orgId+dateString+RandomId; 
        User User = new User(firstname = 'ABC', 
                             lastName = 'XYZ', 
                             email = uniqueName + '@test' + orgId + '.org', 
                             Username = uniqueName + '@test' + orgId + '.org', 
                             EmailEncodingKey = 'ISO-8859-1', 
                             Alias = uniqueName.substring(18, 23), 
                             TimeZoneSidKey = 'America/Los_Angeles', 
                             LocaleSidKey = 'en_US', 
                             LanguageLocaleKey = 'en_US', 
                             ProfileId = pf.Id,
                             UserRoleId = roleId.Id
                            ); 
        
        insert user;
        UserRole roleIdIct =[select id,name,developername from userrole where name='ICT Sales Executives'];
        //insert roleId; 
        
        String orgId1 =UserInfo.getOrganizationId(); 
        String dateString1 =String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','') ;
        Integer RandomId1 =Integer.valueOf(Math.rint(Math.random()*1000000)); 
        String uniqueName1 =orgId+dateString+RandomId; 
        User user1 =new User(firstname = 'XYZ', 
                             lastName = 'RBL', 
                             email = uniqueName + '@test1' + orgId + '.org', 
                             Username = uniqueName + '@test1' + orgId + '.org', 
                             EmailEncodingKey = 'ISO-8859-1', 
                             Alias = uniqueName.substring(18, 23), 
                             TimeZoneSidKey = 'America/Los_Angeles', 
                             LocaleSidKey = 'en_US', 
                             LanguageLocaleKey = 'en_US', 
                             ProfileId = pf.Id,
                             UserRoleId = roleIdIct.Id
                            ); 
        
        insert user1;
        
        UserRole roleIdBDM =[select id,name,developername from userrole where developername='Business_Development_Manager'];
        //insert roleId; 
        
        String orgId2 =UserInfo.getOrganizationId(); 
        String dateString2 =String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','') ;
        Integer RandomId2 =Integer.valueOf(Math.rint(Math.random()*1000000)); 
        String uniqueName2 =orgId+dateString+RandomId; 
        User user2 =new User(firstname = 'XYZ', 
                             lastName = 'RBL2', 
                             email = uniqueName + '@test2' + orgId + '.org', 
                             Username = uniqueName + '@test2' + orgId + '.org', 
                             EmailEncodingKey = 'ISO-8859-1', 
                             Alias = uniqueName.substring(18, 23), 
                             TimeZoneSidKey = 'America/Los_Angeles', 
                             LocaleSidKey = 'en_US', 
                             LanguageLocaleKey = 'en_US', 
                             ProfileId = pf.Id,
                             UserRoleId = roleIdBDM.Id
                            ); 
        
        insert user2; 
        System.runAs(user1)
        {  
            
            Product2 prod = new Product2(
                Name = '365 Microsoft commercial',
                Family = 'ICT',
                recordTypeId = recordTypeId,
                Unit_Price__c = 1020,
                CatalogItemId__c = '1241431cdwvcwev',
                Supported_Billing_Frequency__c = 'Monthly;Annual;Triennial');
            Insert prod;
            
            Pricebook2 customPricebook = new Pricebook2(
                Name = 'Reseller PB',
                //Account__c = a.Id,
                IsActive = true
            );
            insert customPricebook;
            
            /* Create Standard Pricebook Entry*/
            PricebookEntry pbe1 = new PricebookEntry(
                Pricebook2Id = Test.getStandardPricebookId(),
                Product2Id = prod.Id,
                UnitPrice = 1020,
                //Addon_Unit_Price__c = 1020,
                IsActive = true
            );
            Insert pbe1;
            /* Create Custom Pricebook Entry*/
            PricebookEntry pbe = new PricebookEntry(
                Pricebook2Id = customPricebook.Id,
                Product2Id = prod.Id,
                UnitPrice = 1020,
                //Addon_Unit_Price__c = 1019,
                IsActive = true
            );
            Insert pbe;   
            
            Account a=new Account(Name='test account',Industry = 'Tourism & Trade' ,Team_Lead__c=user.Id);
            insert a;
            
            Contact con = new Contact(FirstName='Test', LastName='Contact', Email='chetan.singh@girikon.com');
            insert con;
            Id oppRecordType = Schema.SObjectType.Opportunity.getRecordTypeInfosByDevelopername().get('Mobile').getRecordTypeId();
            Opportunity opp = new Opportunity(Name='Test Opportunity',RecordTypeId=oppRecordType, StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', Team_Lead__c = user.Id,
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id, CloseDate=System.today(), contact__c=con.id,SignOff_File_Uploaded__c = false
                                             , AccountId = a.Id);
            insert opp;
            
            // Add product and Pricebook to the particular opportunity using OpportunityLineItem 
            OpportunityLineItem oppLineItem = new OpportunityLineItem();
            oppLineItem.OpportunityId = opp.Id;
            oppLineItem.PricebookEntryId = pbe.Id;
            oppLineItem.UnitPrice = 7000;
            oppLineItem.Quantity = 5;
            insert oppLineItem;
            
            //Invoice__c invoice = new Invoice__c(Opportunity__c = opp.Id);
        	//insert invoice;         
            
        }
    }

    
    @isTest
    static void testGetOppLineItem() 
    {
        String acc = [Select Id From Account].Id;
        String opp = [Select Id From Opportunity].Id;
        String prod = [Select Id From product2].Id;
   
        OpportunityLineItem testLineItem = new OpportunityLineItem(
            Quantity = 2,
            Product2Id = prod,
            Unit_Price__c = 100.00,
            GST__c = 10.00,
            TotalPrice = 100,
            OpportunityId = opp
            // Add other required fields
        );
        insert testLineItem;

        Test.startTest();

        // Call the method
        List<OpportunityLineItem> result = SubsidyControler.getOppLineItem(opp);
		List<Subsidy__c> result1 = SubsidyControler.getSubsidyList(opp);
        Test.stopTest();

        // Verify the result
        System.assertNotEquals(null, result, 'Result should not be null');
        //System.assertEquals(1, result.size(), 'Expected one OpportunityLineItem in the list');
        // Add more assertions based on your specific requirements
    }

    // Repeat a similar pattern for other methods in the SubsidyControler class

    // Example for getDetails method
    @isTest
    static void testGetDetails() {
        // Create test data
        
        String opp = [Select Id From Opportunity].Id;
        
        Test.startTest();
        // Call the method
        SubsidyControler.wrapperDetail result = SubsidyControler.getDetails(opp);
        
        Test.stopTest();

        // Verify the result or perform additional assertions as needed
        System.assertNotEquals(null, result, 'Result should not be null');
        // Add more assertions based on your specific requirements
    }

    @isTest
    static void saveDetail() {
        // Create test data
        String acc = [Select Id From Account].Id;
        String opp = [Select Id From Opportunity].Id;
        
        Subsidy__c sub = new Subsidy__c(Opportunity__c = opp, Total_Amount__c = 100, Account__c = acc, Status__c = 'Draft');
        
        Test.startTest();

        // Call the method
        SubsidyControler.saveDetail(sub);
        Test.stopTest();

        // Verify the result or perform additional assertions as needed
        Subsidy__c insertedSubsidy = [SELECT Id FROM Subsidy__c WHERE Id = :sub.Id LIMIT 1];
        System.assertNotEquals(null, insertedSubsidy, 'Subsidy__c record should be inserted');
        // Add more assertions based on your specific requirements
    }
}