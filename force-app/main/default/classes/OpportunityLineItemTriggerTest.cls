/*
* Created By: RK	
* Date : 26-12-2023
* Class Name : CreateContact
* Last ModifiedDate : 26-12-2023
*/
@isTest
public class OpportunityLineItemTriggerTest {
    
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
            insert prod;
            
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
            insert pbe1;

            Account a=new Account(Name='test account',Industry = 'Tourism & Trade' ,Team_Lead__c=user.Id,
                                 Website = 'www.testvoda.com',Employer_Address__c = '125 Test St',Number_of_Employees__c = 'Individual',
								 Type = 'Competitor',BillingPostalCode ='202001');
            insert a;
            
          String OpprecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('ICT').getRecordTypeId();
            Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', Team_Lead__c = user.Id,
                                              ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id, CloseDate=System.today(), AccountId = a.Id
                                             ,Opportunity_Score__c='Low',Requirement_Gathering_Status__c = 'Received',recordTypeId = OpprecordTypeId);
            
            insert opp;
            
        }
    }

    @isTest
    static void OpportunityLineItemTest() {
        // Test data setup
        User user = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'XYZ'];
        User user1 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL'];
        User user2 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL2'];
        string Opp = [Select Id from Opportunity ].Id;
        string Prodt = [Select Id from Product2].Id;
        string Pbe = [Select Id from PricebookEntry].Id;

        OpportunityLineItem testLineItem = new OpportunityLineItem(
            OpportunityId = Opp,
            PricebookEntryId = pbe,
            Product2Id = Prodt,
            Quantity = 5,
            TotalPrice = 1000);

        Test.startTest();
        insert testLineItem;
        Test.stopTest();

        // Assert the values after trigger execution
        OpportunityLineItem updatedLineItem = [SELECT Id, GST__c, Total_Gst__c, Total_Amount__c, SetUp_Fee__c, Unit_Price__c FROM OpportunityLineItem WHERE Id = :testLineItem.Id LIMIT 1];

        System.assertEquals(10, updatedLineItem.GST__c); // Assuming GST percentage is set to 10 in the label
        System.assertEquals(100.00, updatedLineItem.Total_Gst__c); // Assuming TotalPrice * GST% = 1000 * 10% = 100
        System.assertEquals(1100.00, updatedLineItem.Total_Amount__c); // Assuming TotalPrice + Total GST = 1000 + 100 = 1100
        //System.assertEquals(testProduct.SetUp_Fee__c, updatedLineItem.SetUp_Fee__c); // Assuming Setup Fee is copied from the product
        System.assertEquals(200.00, updatedLineItem.Unit_Price__c); // Assuming TotalPrice / Quantity = 1000 / 5 = 200
    }
}