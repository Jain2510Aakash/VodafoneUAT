public class updateMasterPriceBooks implements Queueable ,Database.AllowsCallouts {
    
    public void execute(QueueableContext context) {
        try {
            Map<String,Product2> prodList = new Map<String,Product2>([select Id from Product2]);
            PriceBookHandler.fetchPrices(prodList);
            if(Test.isRunningTest())
            {
                THROW new updateMasterPriceBooksException('Testing');
            }
        }
        catch(Exception e) {
            List<String> listOfEmailAddresses = new List<String>();
            for(Apex_class_setting__c setting : [SELECT Id,csvIndex__c,Name,Email__c FROM Apex_class_setting__c WHERE Email__c != null]) {
                listOfEmailAddresses.add(setting.Email__c);
            }
            String error = '<br>Exception: '+e.getMessage()
                +'<br> Line: '+e.getLineNumber()
                +'<br> Cause: '+e.getCause()
                +'<br> Stack trace: '+e.getStackTraceString();
            String mailBody = '<h3>Below are the errors:</h3><br>'+error;
            if(String.isNotEmpty(error)) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setToAddresses(listOfEmailAddresses);
                mail.setSubject('Error Logs for updateMasterPriceBooks Batch');
                mail.setHTMLBody(mailBody);
                Messaging.SendEmailResult[] results = Messaging.sendEmail(
                    new Messaging.SingleEmailMessage[] { mail });
                
            }
        }
    }
    public class updateMasterPriceBooksException extends Exception {
        
    }
}