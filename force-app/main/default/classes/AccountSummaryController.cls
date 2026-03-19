public with sharing class AccountSummaryController {
    public Account account { get; set; }
    public List<EmailMessage> emailMessages { get; set; }

    public AccountSummaryController(ApexPages.StandardController stdController) {
        this.account = (Account)stdController.getRecord();
        this.emailMessages = [SELECT Subject, FromAddress, ToAddress, MessageDate
                              FROM EmailMessage
                              WHERE ParentId IN (SELECT Id FROM Case WHERE AccountId = :account.Id)
                              ORDER BY MessageDate DESC];
    }
}