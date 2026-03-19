/*
Created By          : Girikon (Mohd Sahil)
Created On          : Dec 07, 2023
@description        : This test class covered ICTQuoteController,QuoteLineItemTriggerHandler and QuoteLineItemTrigger.

Modification log --
Modified By         : 
Modified On         : 
@descrption         : 
*/
@isTest
public class ICTQuoteControllerTest {
   @testSetup
    static void setupTestData(){
        String recordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Vodafone').getRecordTypeId();
        String quoteRecordType = Schema.SObjectType.Quote.getRecordTypeInfosByName().get('ICT').getRecordTypeId();
        String opportunityRecordType = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Mobile').getRecordTypeId();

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
            string  gsRecordTypeID = Schema.getGlobalDescribe().get('Contact').getDescribe().getRecordTypeInfosByName().get('Authorized Signatory').getRecordTypeId();
            Contact testContact = new Contact(LastName = 'Test Last Name', FirstName = 'Test First Name', Phone = '123-456-7890', 
                                              Email = 'test@girikon.com', AccountId = testAccount.Id,recordtypeid=gsRecordTypeID,MailingCountry='Australia');
            insert testContact;
    
            Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', 
                                              Team_Lead__c = uu.Id,recordTypeId=opportunityRecordType,Nature_of_Enquiry__c  = 'Mobile',
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id,
                                              CloseDate=System.today(), AccountId = testAccount.Id);
                                            
			insert opp;

             Product2 prod = new Product2(
                Name = '365 Microsoft commercial',
                Family = 'Mobile',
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
            
            Quote qt=new Quote();
            qt.RecordTypeId=quoteRecordType;
            qt.Name='test Quate';
            qt.Status='Draft';
            qt.OpportunityId = opp.Id;
 			qt.Pricebook2Id=Test.getStandardPricebookId();
            qt.ExpirationDate = system.today().addDays(5);
            qt.Line_Manager__c=user2.Id;
     		insert qt; 
            
            QuoteLineItem qiItem = new  QuoteLineItem(QuoteId = qt.Id ,Product2Id=prod.Id  , PricebookEntryId=pbe1.Id, Quantity =1 , UnitPrice=123 );
       		insert  qiItem; 
        }      
    }
    
    @isTest
    public static void updateQuoteStatus()
    {
        Quote qt = [Select Id,Name,OpportunityId,Status from Quote where Status='Draft'];
        //Update Status "Draft" to "Needs Review".
        qt.Status = 'Needs Review';
        update qt;
        //Update Status "Needs Review" to "Presented"
        qt.Status = 'Presented';
        update qt;
        
        PageReference pageRef = Page.ICT_Quote;
        Test.setCurrentPage(pageRef);
        ApexPages.Standardcontroller sc = new ApexPages.Standardcontroller(qt);
        ApexPages.currentPage().getParameters().put('Id',qt.id);
       		
        Test.startTest();
        ICTQuoteController objVFC = new ICTQuoteController(sc);
        ICTQuoteController.quoteUpdateAction(qt);
        ICTQuoteController.getQuoteDetails(qt.Id);
        
        Test.StopTest();    
    }
    
}