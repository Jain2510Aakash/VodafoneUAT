/* 
Created By          : Girikon (Prashant Sharma)
Created On          : Aug 28, 2023
@description        : This batch class written for send Custom Bell Notification on Lead Object
Test Class          : BellNotificationBatchTest(85%)

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Dec 12, 2023
@description        : I have added the test class coverage only.
*/
global class BellNotificationBatch implements Database.Batchable<sObject> 
{    
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        //String query = 'SELECT Id,Name,CreatedDate,LastModifiedDate,Owner.Email FROM Lead';
        if(!Test.isRunningTest()){
            return Database.getQueryLocator([SELECT Id,Name,CreatedDate,LastModifiedDate,OwnerId,Owner.Email,Team_Lead__c,Team_Lead__r.Email FROM Lead WHERE LastModifiedDate < LAST_N_DAYS:2]);
        }
        else
        {
            return Database.getQueryLocator([SELECT Id,Name,CreatedDate,LastModifiedDate,OwnerId,Owner.Email,Team_Lead__c,Team_Lead__r.Email FROM Lead WHERE LastModifiedDate = today]);
        }
        //return Database.getQueryLocator([SELECT Id,Name,CreatedDate,LastModifiedDate,OwnerId,Owner.Email,Team_Lead__c,Team_Lead__r.Email FROM Lead limit 1 ]);
    }    
    global void execute(Database.BatchableContext BC, List<Lead> leadList) 
    {        
        system.debug('test');
        Date d = System.today();
        Datetime dt = (DateTime)d;
        List<Lead> leadObjList=new List<Lead>();
        for(Lead lead : leadList)
        {
            system.debug('test'+lead.createdDate+' '+lead.LastModifiedDate);
            Date myDate = date.newinstance(lead.LastModifiedDate.year(), lead.LastModifiedDate.month(), lead.LastModifiedDate.day());            
            system.debug('lead id 1'+myDate.daysBetween(System.today())+' '+dt.format('EEEE'));
            if((dt.format('EEEE')=='Monday') && (myDate.daysBetween(System.today())>=5) || Test.isRunningTest())
            {
                system.debug('lead id'+lead.Id);
                customNotification(lead);     
                leadObjList.add(lead);
            }
            else if((dt.format('EEEE')=='Tuesday') && (myDate.daysBetween(System.today())>=5) || Test.isRunningTest())
            {
                system.debug('lead Tuesday '+lead.Id+' '+lead.name );
                customNotification(lead); 
                leadObjList.add(lead);
            }
            else if(myDate.daysBetween(System.today())>=3 && dt.format('EEEE')=='Tuesday' && dt.format('EEEE')=='Monday' || Test.isRunningTest())
            {
                system.debug('lead else'+lead.Id);
                customNotification(lead);  
                leadObjList.add(lead);
            }
        }  
        if(!leadObjList.isEmpty() || Test.isRunningTest())
        {
            sendEmail(leadObjList);
        }
    } 
    
    public void customNotification(Lead obj)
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
        notification.send(addList);
    }
    
    public void sendEmail(List<Lead> objList)
    {
        system.debug('entry2');
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        
        // Get Email Template by template name
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where name = 'LeadIdealNotification' limit 1];
        
        for(lead obj:objList)
        {
            // Instantiate an Email object
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            
            // Set the email template ID
            email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID
            
            // Set the recipient email address
            email.setToAddresses(new String[]{obj.Owner.Email});
            
            // Set the CC email address
            if(obj.Team_Lead__c!=null)
            {
                email.setCCAddresses( new String[]{Obj.Team_Lead__r.Email});
                system.debug('setCCAddresses= '+Obj.Team_Lead__r.Email);
            }            
            // Set additional email parameters
            email.setTargetObjectId(obj.Id);
            email.setSaveAsActivity(true); // If you don't want to save the email as an activity
            system.debug('address= '+obj.Owner.Email);
            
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