public class CustomerAcknwoledgementReminder {
        
    	@InvocableMethod(label='Send Customer reminder' description='send an cutomser reminder')
        public static void sendCustomevoidrReminder(List<ID> ids){

        	System.debug('Flow calling apex with Ids'+ids);
            List<Trial__c> reqObjList=new List<Trial__c>();
            Trial__c obj = [SELECT Id, Name,Start_Date__c,Contact__r.Email,Contact__r.OwnerId,Sent_Date__c,Sent_To_Customer_Date__c,Contact__c,Trial_Type__c, Status__c,Opportunity__r.Owner.Email,Opportunity__r.Contact__c,Opportunity__r.Line_Manager__c,Opportunity__r.Line_Manager__r.Email,Opportunity__r.Team_Lead__r.Email,Opportunity__r.Team_Lead__c,Opportunity__r.ICT_Sales_Executive__r.Email,Opportunity__r.ICT_Sales_Executive__c from Trial__c where Id=:ids[0]  AND Status__c='Sent to Customer'];
            
            List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();        
            // Get Email Template by template name
            List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'TrialCustomerReminderEmail' limit 1];
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setTemplateId(emailTemplate[0].Id);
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
            email.setTargetObjectId(obj.Contact__c);
			System.debug('email>>>'+email);
            email.setSaveAsActivity(false); // If you don't want to save the email as an activity
            email.setWhatId(obj.Id);            
            mails.add(email);
            
            if(!mails.isEmpty())
            {
                // Send the email
                Messaging.SendEmailResult[] results = Messaging.sendEmail(mails);  
                System.debug('results>>>>'+results);
            }
        
        }
    
}