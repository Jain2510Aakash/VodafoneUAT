global class QuoteReminderNotificationBatch implements Database.Batchable<sObject> {
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        //String query = 'SELECT Id,Name,CreatedDate,LastModifiedDate,Owner.Email FROM Lead';
        return Database.getQueryLocator([SELECT Id, Name,Sent_Date__c, Status, ContactId FROM Quote WHERE Sent_Date__c < LAST_N_DAYS:2 AND Status IN ('Presented','In Review')]);
    }   
    global void execute(Database.BatchableContext BC, List<Quote> recordList) 
    {        
        system.debug('test');
        Date d = System.today();
        Datetime dt = (DateTime)d;
        List<Quote> reqObjList=new List<Quote>();
        for(Quote obj : recordList)
        {
            Date myDate = date.newinstance(obj.Sent_Date__c.year(), obj.Sent_Date__c.month(), obj.Sent_Date__c.day());            
            system.debug('req id 1'+myDate.daysBetween(System.today())+' '+dt.format('EEEE'));
            if((dt.format('EEEE')=='Monday') && (myDate.daysBetween(System.today())>=5))
            { 
                reqObjList.add(obj);
            }
            else if((dt.format('EEEE')=='Tuesday') && (myDate.daysBetween(System.today())>=5))
            {
                reqObjList.add(obj);
            }
            else if(myDate.daysBetween(System.today())>=3 && dt.format('EEEE')!='Tuesday' && dt.format('EEEE')!='Monday')
            { 
                reqObjList.add(obj);
            }
        }  
        if(!reqObjList.isEmpty())
        {
            sendEmail(reqObjList);
        }
    } 
    public void sendEmail(List<Quote> reqObjList)
    {
        system.debug('entry2');
        List<Quote> approverList=new List<Quote>();
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();        
        // Get Email Template by template name
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'Quote_Acceptance_reminder_to_customer' limit 1];
        
        for(Quote obj:reqObjList)
        {
            if(obj.Status=='Presented')
            {
                // Instantiate an Email object
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                
                // Set the email template ID
                email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID  
                
                // Set additional email parameters
                email.setTargetObjectId(obj.ContactId);
                email.setSaveAsActivity(false); // If you don't want to save the email as an activity
                email.setWhatId(obj.id);
                
                mails.add(email);                
            }
            else
            {
                approverList.add(obj);
            }
        }
        if(!mails.isEmpty())
        {
            // Send the email
            Messaging.SendEmailResult[] results = Messaging.sendEmail(mails);  
            System.debug('results>>>>'+results);
        }
        if(!approverList.isEmpty())
        {
           sendMailToApprover(approverList); 
        }
    }   
    public void sendMailToApprover(List<Quote> quoteList)
    {
        system.debug('Approver= '+quoteList);
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();        
        // Get Email Template by template name
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'Quote_Acceptance_reminder_to_HOD_CCO' limit 1];
        List<ProcessInstanceWorkitem> workList=[SELECT Id, OriginalActorId, ActorId, ProcessInstanceId,ProcessInstance.TargetObjectId FROM ProcessInstanceWorkitem where ProcessInstance.TargetObjectId  IN : quoteList AND ProcessInstance.Status ='Pending'];
         system.debug('Approver 1= '+workList);
        for(ProcessInstanceWorkitem obj:workList)
        {
            system.debug('Approver Entry= '+obj.ActorId);
            // Instantiate an Email object
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            
            // Set the email template ID
            email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID  
            
            // Set additional email parameters
            email.setTargetObjectId(obj.ActorId);
            email.setSaveAsActivity(false); // If you don't want to save the email as an activity
            email.setWhatId(obj.ProcessInstance.TargetObjectId);            
            mails.add(email);  
        }
        if(!mails.isEmpty())
        {
            // Send the email
            Messaging.SendEmailResult[] results = Messaging.sendEmail(mails);  
            System.debug('results>>>>'+results);
        }
    }
    global void finish(Database.BatchableContext BC) 
    {
        // execute any post-processing operations
    }
}