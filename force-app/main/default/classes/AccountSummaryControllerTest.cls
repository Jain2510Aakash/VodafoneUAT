@isTest
public class AccountSummaryControllerTest {
    
    @testSetup
    static void setupTestData() {
        // Create a test Account
        Account testAccount = new Account(
            Name = 'Test Account',
            Industry = 'Communications, ISPs & Tech',
            Phone = '1234567890',
            Website = 'www.test.com',
            BillingCity = 'Test City',
            Team_Lead__c='0055g00000EF4exAAD'
        );
        insert testAccount;
        
        // Create a related Case for EmailMessage
        Case testCase = new Case(
            AccountId = testAccount.Id,
            Subject = 'Test Case'
        );
        insert testCase;

        // Create a test EmailMessage
        EmailMessage testEmail = new EmailMessage(
            Subject = 'Test Email Subject',
            FromAddress = 'test@example.com',
            ToAddress = 'recipient@example.com',
            MessageDate = System.today(),
            ParentId = testCase.Id
        );
        insert testEmail;

        // Create related Contacts, Opportunities, Tasks, Events, and Cases
        Contact testContact = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'john.doe@example.com',
            Phone = '9876543210',
            AccountId = testAccount.Id
        );
        insert testContact;

     

        Task testTask = new Task(
            Subject = 'Test Task',
            ActivityDate = System.today(),
            Status = 'Not Started',
            Priority = 'Normal',
            WhatId = testAccount.Id
        );
        insert testTask;
    }

    @isTest
    static void testAccountSummaryController() {
        // Retrieve the test Account
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];

        // Instantiate the standard controller and your custom controller
        ApexPages.StandardController stdController = new ApexPages.StandardController(testAccount);
        AccountSummaryController controller = new AccountSummaryController(stdController);

        // Call the constructor and check if it initializes correctly
        System.assertNotEquals(controller.emailMessages.size(), 0, 'Email Messages should not be empty');

        // Add assertions to validate that the data is correctly fetched
        System.assertEquals(1, controller.emailMessages.size(), 'The controller should retrieve one email message.');
        System.assertEquals('Test Email Subject', controller.emailMessages[0].Subject, 'Email subject should match the test data.');
    }
}