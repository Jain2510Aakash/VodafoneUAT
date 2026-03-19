public class SendQuote
{
    @InvocableMethod(label='Sent Quote To Customer' description='Sent Quote to Customer with attachment')
    public static void sendQuoteToCustomer(List<InputVariables> request)
    {
        system.debug('request= '+request);
           List<Quote> quoteList=[Select Id,Status,Opportunity.Owner.Email,ContactId,Quote_Number__c,Line_Manager__c,Line_Manager__r.Email,Opportunity.Team_Lead__r.Email,Opportunity.Team_Lead__c,Opportunity.ICT_Sales_Executive__r.Email,Opportunity.ICT_Sales_Executive__c FROM Quote Where id in :request[0].currentQuoteId];
        	if(!quoteList.IsEmpty())
            {
                sendEmail(quoteList[0]);
            }
    }
    public static void sendEmail(Quote obj)
    {
        system.debug('entry2');
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'Quote_to_Customer' limit 1];       
        // Instantiate an Email object
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
        PageReference pref = page.ICT_Quote;
        pref.getParameters().put('id',obj.Id);
        pref.setRedirect(true);
        //Blob b = pref.getContent();
        Blob b ;
        if(Test.isRunningTest()) { 
         b = blob.valueOf('Unit.Test');
        } else {
          b = pref.getContent();
        }
        string fileName=obj.Quote_Number__c+'.pdf';
        system.debug('fileName= '+fileName);
        attach.setFileName(fileName);
        attach.setContentType('application/pdf');
        attach.setBody(b);
        email.setFileAttachments(new Messaging.EmailFileAttachment[]{attach});
        // Set the email template ID
        email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID
        email.setTargetObjectId(obj.ContactId);
        email.setSaveAsActivity(true); // If you don't want to save the email as an activity
        email.setWhatId(obj.id);
        List<String> ccList=new List<String>();
        ccList.add(obj.Line_Manager__r.Email);
        ccList.add(obj.Opportunity.Team_Lead__r.Email);
        ccList.add(obj.Opportunity.Owner.Email);                
        if(obj.Opportunity.ICT_Sales_Executive__c!=null)
        {
            ccList.add(obj.Opportunity.ICT_Sales_Executive__r.Email);
        }
        email.setCCAddresses(ccList);
        
        mails.add(email);
        
        // Send the email
        Messaging.SendEmailResult[] results = Messaging.sendEmail(mails); 
        if(obj.Status=='Approved')
        {
            obj.Status='Presented';
            database.update(obj);
        }
    }
    public class InputVariables{
        @InvocableVariable
        public List<String> currentQuoteId;   
    }
}