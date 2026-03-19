/* 
Created By          : 
Created On          : 
@description        : 
Test Class          : This test class covered ProposalReminderLMNotificationBatch.

Modification log --
Modified By         : Girikon ()
Modified On         : 
@description        : I have written the all test method.
*/
global class ProposalReminderLMNotificationBatch implements Database.Batchable<sObject> {
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        return Database.getQueryLocator([SELECT Id, Name, Status__c, Opportunity__c, Line_Manager__c, Line_Manager_Name__c, 
                                         Opportunity_Owner_Name__c, Sent_Date__c FROM Praposal_Request__c WHERE Sent_Date__c 
                                         < LAST_N_DAYS:2 AND Status__c='Sent For Approval']);
    }    
    global void execute(Database.BatchableContext BC, List<Praposal_Request__c> recordList) 
    {        
        system.debug('test');
        Date d = System.today();
        Datetime dt = (DateTime)d;
        List<Praposal_Request__c> reqObjList=new List<Praposal_Request__c>();
        for(Praposal_Request__c obj : recordList)
        {
            Date myDate = date.newinstance(obj.Sent_Date__c.year(), obj.Sent_Date__c.month(), obj.Sent_Date__c.day());            
            system.debug('req id 1'+myDate.daysBetween(System.today())+' '+dt.format('EEEE'));
            if((dt.format('EEEE')=='Monday') && (myDate.daysBetween(System.today())>=5))
            {
                system.debug('req id'+obj.Id);
                //customNotification(lead);     
                reqObjList.add(obj);
            }
            else if((dt.format('EEEE')=='Tuesday') && (myDate.daysBetween(System.today())>=5))
            {
                system.debug('req Tuesday '+obj.Id+' '+obj.name );
                //customNotification(lead); 
                reqObjList.add(obj);
            }
            else if(myDate.daysBetween(System.today())>=3 && dt.format('EEEE')!='Tuesday' && dt.format('EEEE')!='Monday')
            {
                system.debug('req else'+obj.Id);
                //customNotification(lead);  
                reqObjList.add(obj);
            }
        }  
        if(!reqObjList.isEmpty())
        {
            sendEmail(reqObjList);
        }
    } 
    
    //this method is no longer use in this class (Chetan Singh)
   /* public void customNotification(Lead obj)
    {    
        system.debug('entry1');
        Messaging.CustomNotification notification = new Messaging.CustomNotification();
        CustomNotificationType type = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Bell_Notification' limit 1];
        notification.setNotificationTypeId(type.Id);
        notification.setTitle('New Order Received');
        
        notification.setBody('View Receipt for order');
        System.debug('Reciving lead Id>>'+obj.Id);
        notification.setTargetId(obj.Id);
        Set<String> addList = new Set<String>();
        if(obj.Team_Lead__c!=null)
        {
            addList.add(obj.Team_Lead__c);   
        }
        addList.add(obj.OwnerId);
        System.debug('User id>>'+addList);
        notification.send(addList);
    }*/ 
    
    public void sendEmail(List<Praposal_Request__c> reqObjList)
    {
        system.debug('entry2');
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        
        // Get Email Template by template name
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'Send_Proposal_Approval_Reminder_To_LM' limit 1];
        
        for(Praposal_Request__c obj:reqObjList)
        {
            // Instantiate an Email object
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            
            // Set the email template ID
            email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID
            
            // Set the recipient email address
            //email.setToAddresses(new String[]{obj.Owner.Email});
            
            /* Set the CC email address
            if(obj.Team_Lead__c!=null)
            {
                email.setCCAddresses( new String[]{Obj.Team_Lead__r.Email});
                system.debug('setCCAddresses= '+Obj.Team_Lead__r.Email);
            }        */    
            // Set additional email parameters
            email.setTargetObjectId(obj.Line_Manager__c);
            email.setSaveAsActivity(false); // If you don't want to save the email as an activity
            email.setWhatId(obj.id);
            
            mails.add(email);
        }
        // Send the email
        Messaging.SendEmailResult[] results = Messaging.sendEmail(mails);
        
        // Check email sending results
        //if (results[0].isSuccess()) 
        //{
        //  System.debug('Email sent successfully.');
        //} 
        // else 
        //{
        // System.debug('Email sending failed.');
        //System.debug('Error message: ' + results[0].getErrors()[0].getMessage());
        // }        
    }   
    
    global void finish(Database.BatchableContext BC) 
    {
        // execute any post-processing operations
    }
}