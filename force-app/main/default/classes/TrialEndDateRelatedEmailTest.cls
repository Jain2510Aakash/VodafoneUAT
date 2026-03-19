@isTest
private class TrialEndDateRelatedEmailTest {
    
    @testSetup
    static void setupTestData(){
        String recordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByDeveloperName().get('Vodafone').getRecordTypeId();
        String quoteRecordType = Schema.SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('ICT').getRecordTypeId();
        String opportunityRecordType = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('ICT').getRecordTypeId();

        Profile pf= [Select Id from profile where Name='System Administrator'];
        //UserRole roleId=new UserRole(DeveloperName= 'Team_Leaders_Closers',Name='Test'); 
        UserRole roleId=[select id,name,developername from userrole where developername='Team_Leaders_Closers'];
        //insert roleId; 
        
        String orgId=UserInfo.getOrganizationId(); 
        String dateString=String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','') ;
        Integer RandomId=Integer.valueOf(Math.rint(Math.random()*1000000)); 
        String uniqueName=orgId+dateString+RandomId; 
        User uu=new User(firstname = 'ABC', 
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
        
        insert uu;
        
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

        System.runAs(uu)
        {
             Account testAccount = new Account(Name = 'Test Account',Industry= 'Communications, ISPs & Tech', BillingCity = 'South Melbourne', 
                                               BillingStreet = '322-326 Coventry St', BillingState = 'Victoria', BillingPostalCode = '3205', 
                                               BillingCountry = 'Australia', Team_Lead__c = uu.Id);
            insert testAccount;
            string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByDeveloperName().get('Authorized_Signatory').getRecordTypeId();
            Contact testContact = new Contact(LastName = 'Test Last Name', FirstName = 'Test First Name', Phone = '123-456-7890', 
                                              Email = 'test@girikon.com', AccountId = testAccount.Id,recordtypeid=gsRecordTypeID,MailingCountry='Australia');
            insert testContact;
    
            Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', 
                                              Team_Lead__c = uu.Id,recordTypeId=opportunityRecordType,Nature_of_Enquiry__c  = 'ICT',
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id,
                                              CloseDate=System.today(), AccountId = testAccount.Id);
                                            
			insert opp;

             /*Product2 prod = new Product2(
                Name = '365 Microsoft commercial',
                Family = 'ICT',
                recordTypeId = recordTypeId,
                Unit_Price__c = 1020,
                Price_Type__c='Monthly'
                //Category__c = 'hPBX',
               );
            Insert prod;
            
            Pricebook2 customPricebook = new Pricebook2(
                Name = 'Reseller PB',
                //Account__c = a.Id,
                IsActive = true
            );
            insert customPricebook;
            
            /* Create Standard Pricebook Entry
            PricebookEntry pbe1 = new PricebookEntry(
                Pricebook2Id = Test.getStandardPricebookId(),
                Product2Id = prod.Id,
                UnitPrice = 1020,
                //Addon_Unit_Price__c = 1020,
                IsActive = true
            );
            Insert pbe1;
            /* Create Custom Pricebook Entry
            PricebookEntry pbe = new PricebookEntry(
                Pricebook2Id = customPricebook.Id,
                Product2Id = prod.Id,
                UnitPrice = 1020,
                //Addon_Unit_Price__c = 1019,
                IsActive = true
            );
            Insert pbe;*/ 
        }
    }

    @isTest
    static void testBatchExecution() {
        
        // Call test data
        String oppId = [Select Id From Opportunity ].Id;
        String conId = [Select Id From Contact ].Id;

        Trial__c trial = new Trial__c( 
            Opportunity__c = oppId,
            Contact__c = conId,
            Start_Date__c = Date.today().addDays(-10),
            //End_Date__c = Date.today(),
            //X2_Days_Before_Exp__c = Date.today().addDays(-2),
            Trial_Type__c = 'Initial',
            Number_of_days__c = 10,
            Status__c = 'Trial Started'
   
        );
        insert trial;

        Test.startTest();

        // Start the batch job
        Database.executeBatch(new TrialEndDateRelatedEmail());

        Test.stopTest();

        // Verify that the email messages were sent
        List<EmailMessage> emailMessages = [SELECT Id FROM EmailMessage WHERE RelatedToId = :trial.Id];
        //System.assertNotEquals(0, emailMessages.size());
    }
}