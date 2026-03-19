global class TrialReminderNotificationBatch implements Database.Batchable<sObject> {
    Map<String,String> mapTrialOrType = new Map<String,String>();
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        return Database.getQueryLocator([SELECT Id, Name,Start_Date__c,Sent_Date__c,Contact__c,Trial_Type__c, Status__c FROM Trial__c WHERE Sent_Date__c < LAST_N_DAYS:2 AND Status__c='Sent for Approval to HOD']);
    }   
    global void execute(Database.BatchableContext BC, List<Trial__c> recordList) 
    {        
        system.debug('test');
        Date d = System.today();
        Datetime dt = (DateTime)d;
        
        List<Trial__c> reqObjList=new List<Trial__c>();
        for(Trial__c obj : recordList)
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
        System.debug('mapTrialOrType>>>>'+mapTrialOrType);		
        if(!reqObjList.isEmpty())
        {
            sendMailToApprover(reqObjList);
        }
    } 
    
    
    public void sendMailToApprover(List<Trial__c> quoteList)
    {
        for(Trial__c obj : quoteList)
        {
            mapTrialOrType.put(obj.Id,obj.Trial_Type__c);
        }
        system.debug('Approver= '+quoteList);
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();        
        // Get Email Template by template name
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'Trial_Acceptance_reminder_to_HOD_CCO' limit 1];
        List<EmailTemplate> emailTemplate1=[Select id from EmailTemplate where DeveloperName  = 'Ex_Trial_Acceptance_reminder_to_HOD_CCO' limit 1];
        List<ProcessInstanceWorkitem> workList=[SELECT Id, OriginalActorId, ActorId, ProcessInstanceId,ProcessInstance.TargetObjectId FROM ProcessInstanceWorkitem where ProcessInstance.TargetObjectId  IN : quoteList AND ProcessInstance.Status ='Pending'];
        system.debug('Approver 1= '+workList);
        for(ProcessInstanceWorkitem obj:workList)
        {
            system.debug('Approver Entry= '+obj.ActorId);
            // Instantiate an Email object
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            System.debug('obj.ProcessInstance.TargetObjectId>>>>'+obj.ProcessInstance.TargetObjectId);
            if(mapTrialOrType.containsKey(obj.ProcessInstance.TargetObjectId))
            {
                if(mapTrialOrType.get(obj.ProcessInstance.TargetObjectId)=='Initial')
                {
                    email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID 
                }
                else
                {
                    email.setTemplateId(emailTemplate1[0].Id); // Replace with your actual template1 ID                                                                                           }
                }
                email.setTargetObjectId(obj.ActorId); email.setSaveAsActivity(false); // If you don't want to save the email as an activity email.setWhatId(obj.ProcessInstance.TargetObjectId);            
                mails.add(email);  
            }
            if(!mails.isEmpty())
            { 
                Messaging.SendEmailResult[] results = Messaging.sendEmail(mails); 
            }
    	}
    }
    global void finish(Database.BatchableContext BC) 
    {
        // execute any post-processing operations
    }
}