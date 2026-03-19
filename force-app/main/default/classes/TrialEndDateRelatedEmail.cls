global class TrialEndDateRelatedEmail implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext bc) {
                //return Database.getQueryLocator([Select Id,Name,Opportunity__r.Team_Lead__r.Email,X2_Days_Before_Exp__c,End_Date__c,Opportunity__r.Owner.Email,Contact__c from Trial__c where Status__c='Trial Started'  AND (X2_Days_Before_Exp__c=Today OR (End_Date__c=Today))]);
                return Database.getQueryLocator([Select Id,Status__c,Contact__r.Email,Contact__c,X2_Days_Before_Exp__c,End_Date__c,Opportunity__r.Owner.Email,Opportunity__r.Contact__c,Opportunity__r.Line_Manager__c,Opportunity__r.Line_Manager__r.Email,Opportunity__r.Team_Lead__r.Email,Opportunity__r.Team_Lead__c,Opportunity__r.ICT_Sales_Executive__r.Email,Opportunity__r.ICT_Sales_Executive__c FROM Trial__c where Status__c='Trial Started'  AND (X2_Days_Before_Exp__c=Today OR (End_Date__c=Today))]);
    
	}
    global void execute(Database.BatchableContext bc, List<Trial__c> recordList){
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();        
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'X2_Days_Before_Trial_Expire' limit 1];
        List<EmailTemplate> emailTemplate1=[Select id from EmailTemplate where DeveloperName  = 'Trial_Expire' limit 1];
        //List<User> userHOD = [SELECT Id, Name, Email, Profile.Name, UserRole.Name FROM User where UserRole.Name='CCO' AND Id='005Az000002CMLN'];
        List<String> ccAddresses = new List<String>();
        for(Trial__c trial : recordList)
        {
            //System.debug('Trial Name>>>'+trial.Name);           
            
            if(trial.Opportunity__r.Team_Lead__r.Email!=null){
                ccAddresses.add(trial.Opportunity__r.Team_Lead__r.Email);
            }
            ccAddresses.add(trial.Opportunity__r.Owner.Email);                          
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            
            if(trial.Contact__r.Email!=null){
                email.setToAddresses(new List<String>{trial.Contact__r.Email});
			}
			
			List<String> ccList=new List<String>();
			ccList.add(trial.Opportunity__r.Line_Manager__r.Email);
			ccList.add(trial.Opportunity__r.Team_Lead__r.Email);
			ccList.add(trial.Opportunity__r.Owner.Email);
			System.debug('trial.Opportunity__r.Line_Manager__r.Email>>>'+trial.Opportunity__r.Line_Manager__r.Email);
			System.debug('results1>>>'+trial.Opportunity__r.Team_Lead__r.Email);
			System.debug('results2>>>'+trial.Opportunity__r.Owner.Email);
			System.debug('results3>>>'+trial.Opportunity__r.ICT_Sales_Executive__c);
			if(trial.Opportunity__r.ICT_Sales_Executive__c!=null)
			{
				System.debug('results4>>>'+trial.Opportunity__r.ICT_Sales_Executive__r.Email);
				ccList.add(trial.Opportunity__r.ICT_Sales_Executive__r.Email);
			}
			System.debug('results5>>>'+ccList);
            email.setCCAddresses(ccList);
                    
            if(trial.X2_Days_Before_Exp__c==System.Today()){
                email.setTemplateId(emailTemplate[0].Id); 
            }else if(trial.End_Date__c==System.Today()){
                //ccAddresses.add(userHOD[0].Email);  
                email.setTemplateId(emailTemplate1[0].Id); 
            }
            email.setTargetObjectId(trial.Contact__c);
            email.setSaveAsActivity(false); 
            email.setccAddresses(ccAddresses);
            email.setWhatId(trial.id);               
            mails.add(email);                                                          
            
        }
        if(!mails.isEmpty())
        {
            Messaging.SendEmailResult[] results = Messaging.sendEmail(mails);
            System.debug('results>>>'+results);         
        }
    }
    global void finish(Database.BatchableContext bc){
        // execute any post-processing operations
    }
}