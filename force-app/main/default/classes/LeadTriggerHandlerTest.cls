/* 
Created By          : 
Created On          : 
@description        : 
Test Class          : This test class covered LeadTriggerHandler.

Modification log --
Modified By         : Girikon (Chetan Singh)
Modified On         : Dec 12, 2023
@description        : I have written the all test method.
*/
@isTest
private class LeadTriggerHandlerTest {
    
    @testSetup
    static void setupTestData(){
        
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
        
    }
    
    @isTest
    static void testUpdateLead() 
    {
        User user = [Select Id,UserRoleId,UserRole.name from User Where lastName =:'XYZ'];
        
        system.debug(user);   
        Lead lead1 = new Lead(Status = 'New', Phone = '9876543210', Team_Lead__c = user.Id, FirstName = 'Voda', LastName = 'fone', Industry = 'Tourism & Trade', Email = 'test@mail.com', LeadSource = 'Web to Lead', Company = 'Vodafone');       
        insert lead1;   
        
        Task task = new Task(
            Subject = 'Test Task',
            Priority = 'Normal',
            ActivityDate = Date.today(),
            WhoId = lead1.Id
        );
        insert task;
        
        
        Event event = new Event(
            Subject = 'Test Event',
            ActivityDateTime = Datetime.now().addMinutes(30),
            WhoId = lead1.Id,
            DurationInMinutes = 90
        );
        insert event;
        //Lead l = [Select Status, Team_Lead__c From Lead Where FirstName =: 'Voda'];  
        
        Test.startTest();
        Lead l= new Lead(Id = lead1.Id);
        l.Status = 'Working';
        //l.Team_Lead__c = userId;
        update l;
        Test.stopTest();
    }
}