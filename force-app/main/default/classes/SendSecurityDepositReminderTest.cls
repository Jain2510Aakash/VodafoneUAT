@isTest
private class SendSecurityDepositReminderTest {
    
    @testSetup
    static void setupTestData(){
        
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
        
    }
    
    @isTest
    static void testSendInvoiceToRemCustomer() {
        // Test data setup
        User user = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'XYZ'];
        User user1 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL'];
        User user2 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL2']; 
      


        Contact con = new Contact(FirstName='Test', LastName='Contact', Email='chetan.singh@girikon.com');
        insert con;
        
        Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'Tourism & Trade', Team_Lead__c = user.Id,
            ICT_Sales_Executive__c = user1.Id, Line_Manager__c = user2.Id, CloseDate=System.today(), contact__c=con.id);
        insert opp;

        Invoice__c invoice = new Invoice__c(Opportunity__c = opp.Id);
        insert invoice;

        OpportunityContactRole ocr = new OpportunityContactRole(
            OpportunityId = opp.Id,
            ContactId = con.Id,
            Role = 'Authorized_Signatory'
        );
        insert ocr;

        Test.startTest();
        SendSecurityDepositReminder.sendInvoiceToRemCustomer(new List<String>{invoice.Id});
        Test.stopTest();

    }

    /*@isTest
    static void testSendEmail() {
        // Test data setup
        User user = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'XYZ'];
        User user1 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL'];
        User user2 = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'RBL2'];
		Account a=new Account(Name='test account',Industry = 'Tourism & Trade' ,Team_Lead__c=user.Id);
		insert a;        
        Contact con1 = new Contact(FirstName='Test', LastName='Contact',AccountId=a.Id ,Email='chetan.singh@girikon.com');
        insert con1;
        
        Opportunity opp = new Opportunity(Name='Test Opportunity', StageName='Requirements Gathering',Industry__c = 'SME',Team_Lead__c = user.Id,
            ICT_Sales_Executive__c = user1.Id,Line_Manager__c = user2.Id,Contact__c = con1.Id, CloseDate=System.today(), AccountId = a.Id);
        insert opp;
        
        OpportunityContactRole ocr = new OpportunityContactRole();

		ocr.ContactId = con1.Id;
		ocr.OpportunityId = opp.Id;
		ocr.IsPrimary = True;
		ocr.Role = 'Technical Team';

		insert ocr;

        Invoice__c invoice = new Invoice__c(Opportunity__c = opp.Id);
        insert invoice;

        // Test the method
        Test.startTest();
        SendSecurityDepositReminder.sendEmail(invoice, new List<String>{'chetan.singh@girikon.com'});
        Test.stopTest();

    }*/
}