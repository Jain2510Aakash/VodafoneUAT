/*
* Created By: Rakesh Kumar	
* Date : 20-12-2023
* Test Class : Completed .
* Test Class Name :RequestTriggerTest,TestHelper 
* Description: This Class is use for send acceptance proof copy to customer after customer approval.
* Last ModifiedDate : 26-12-2023
*/
public class SendRequestPdfToCustomer 
{
    @future (callout=true)
    public static void sendInvoiceToRemCustomer(String recordId)
    {
        List<String> emailList=new List<String>();
        List<Request__c> requestList=[SELECT Id,Name, Authorized_Signatory_1__c, Authorized_Signatory_2__c,Generated_Token__c,CreatedBy.Email  FROM Request__c WHERE id = :recordId];
        sendEmail(requestList[0]);
    }
    public static void sendEmail(Request__c  obj)
    {
        system.debug('entry2');
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'Acceptance_Customer_approval' limit 1];       
        // Instantiate an Email object
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
        PageReference pref = page.Acceptance;
        pref.getParameters().put('id',obj.Id); 
        pref.getParameters().put('t',obj.Generated_Token__c);
        pref.setRedirect(true);
        //Blob b = pref.getContent();
        Blob b ;
        if(Test.isRunningTest()) { 
            b = blob.valueOf('Unit.Test');
        } else {
            b = pref.getContentAsPDF();
        }
        string fileName=obj.Name+'.pdf';
        system.debug('fileName= '+fileName);
        attach.setFileName(fileName);
        attach.setContentType('application/pdf');
        attach.setBody(b);
        email.setFileAttachments(new Messaging.EmailFileAttachment[]{attach});
        // Set the email template ID
        email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID
        email.setTargetObjectId(obj.Authorized_Signatory_1__c);
        email.setSaveAsActivity(true); // If you don't want to save the email as an activity
        email.setWhatId(obj.id);
        List<String> ccList=new List<String>();
		ccList.add(obj.CreatedBy.Email);
		email.setCCAddresses(ccList);       
        mails.add(email);        
        // Send the email
        Messaging.SendEmailResult[] results = Messaging.sendEmail(mails); 
    }
}