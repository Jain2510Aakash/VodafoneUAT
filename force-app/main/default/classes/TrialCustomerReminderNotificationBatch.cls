global class TrialCustomerReminderNotificationBatch implements Database.Batchable<sObject> {
	Map<String,String> mapTrialOrType = new Map<String,String>();
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        return Database.getQueryLocator([SELECT Id, Name,Start_Date__c,Contact__r.Email,Contact__r.OwnerId,Sent_Date__c,Sent_To_Customer_Date__c,Contact__c,Trial_Type__c, Status__c,Opportunity__r.Owner.Email,Opportunity__r.Contact__c,Opportunity__r.Line_Manager__c,Opportunity__r.Line_Manager__r.Email,Opportunity__r.Team_Lead__r.Email,Opportunity__r.Team_Lead__c,Opportunity__r.ICT_Sales_Executive__r.Email,Opportunity__r.ICT_Sales_Executive__c FROM Trial__c WHERE Sent_To_Customer_Date__c < LAST_N_DAYS:2 AND Status__c='Sent to Customer']);
    }   
    global void execute(Database.BatchableContext BC, List<Trial__c> recordList) 
    {        
        system.debug('test');
        Date d = System.today();
        Datetime dt = (DateTime)d;
		
        List<Trial__c> reqObjList=new List<Trial__c>();
        for(Trial__c obj : recordList)
        {
            Date myDate = date.newinstance(obj.Sent_To_Customer_Date__c.year(), obj.Sent_To_Customer_Date__c.month(), obj.Sent_To_Customer_Date__c.day());            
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
			mapTrialOrType.put(obj.Id,obj.Trial_Type__c);
        } 
        System.debug('mapTrialOrType>>>>'+mapTrialOrType);		
        if(!reqObjList.isEmpty())
        {
            sendMailToApprover(reqObjList);
        }
    } 

  
    public void sendMailToApprover(List<Trial__c> trialList)
    {
        system.debug('Approver= '+trialList);
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();        
        // Get Email Template by template name
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'TrialCustomerReminderEmail' limit 1];
        //List<EmailTemplate> emailTemplate1=[Select id from EmailTemplate where DeveloperName  = 'Ex_Trial_Acceptance_reminder_to_HOD_CCO' limit 1];
        //List<ProcessInstanceWorkitem> workList=[SELECT Id, OriginalActorId, ActorId, ProcessInstanceId,ProcessInstance.TargetObjectId FROM ProcessInstanceWorkitem where ProcessInstance.TargetObjectId  IN : quoteList AND ProcessInstance.Status ='Pending'];
         system.debug('Approver 1= ');
        for(Trial__c obj:trialList)
        {
            system.debug('Approver Entry= '+obj.Id);
            // Instantiate an Email object
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
			//System.debug('obj.ProcessInstance.TargetObjectId>>>>'+obj.ProcessInstance.TargetObjectId);
			if(mapTrialOrType.containsKey(obj.Id)){
				if(mapTrialOrType.get(obj.Id)=='Initial'){
					System.debug('mapTrialOrType initial>>>>'+mapTrialOrType);	
					email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID 
				}/*else{
					System.debug('mapTrialOrType extension>>>>'+mapTrialOrType);
					email.setTemplateId(emailTemplate1[0].Id); // Replace with your actual template1 ID 
				}*/
			}
            if(obj.Contact__r.Email!=null){
                email.setToAddresses(new List<String>{obj.Contact__r.Email});
			}
			
			List<String> ccList=new List<String>();
			ccList.add(obj.Opportunity__r.Line_Manager__r.Email);
			ccList.add(obj.Opportunity__r.Team_Lead__r.Email);
			ccList.add(obj.Opportunity__r.Owner.Email);                
			if(obj.Opportunity__r.ICT_Sales_Executive__c!=null)
			{
				ccList.add(obj.Opportunity__r.ICT_Sales_Executive__r.Email);
			}
			System.debug('CC Address>>>'+ccList);
			email.setCCAddresses(ccList);
            
            // Set the email template ID
             
            
            // Set additional email parameters			
            //email.setTargetObjectId(obj.Contact__r.OwnerId);
			email.setTargetObjectId(obj.Contact__c);
			System.debug('email>>>'+email);
            email.setSaveAsActivity(false); // If you don't want to save the email as an activity
            email.setWhatId(obj.Id);            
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