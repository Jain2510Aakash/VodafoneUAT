public without sharing class InvoiceController 
{
    @AuraEnabled
    public static List<Invoice__c>  getInvoiceList(String recordId)
    {
        List<Invoice__c> invList=[SELECT Id,Name,CreatedDate,Opportunity__r.Currency_Type__c,Opportunity__c,Account__r.Name,Account__c,Sub_Total__c,Total_GST__c,Total_Amount__c,Status__c FROM Invoice__c WHERE Opportunity__c =: recordId ];
        return invList;
    }
    @AuraEnabled
    public static List<OpportunityLineItem> getOppLineItem(String recordId)
    {
        List<OpportunityLineItem> lineItem=[SELECT Id,Quantity ,Product2.Name, Unit_Price__c, GST__c, Product2Id, ProductCode, OpportunityId FROM OpportunityLineItem WHERE OpportunityId=:recordId];
        return lineItem;
    }
    @AuraEnabled
    public static void saveInvoice(String recordId,List<Invoice_Line_Item__c> invItem)
    {
        List<Opportunity> oppObj=[Select Id,AccountId,Contact__c FROM Opportunity WHERE Id=:recordId];
        Invoice__c invObj=new Invoice__c();
        invObj.Account__c=oppObj[0].AccountId;
        invObj.Opportunity__c=oppObj[0].Id;
        invObj.Discount__c=0;
        DataBase.insert(invObj);
        for(Invoice_Line_Item__c obj:invItem)
        {
            obj.GST__c=Integer.valueOf(System.Label.Quote_GST_Percentage);
            obj.GST_Amount__c=((obj.Sub_Total__c*obj.GST__c)/100).setScale(2);
            obj.Sub_Total__c=obj.Sub_Total__c.setScale(2); 
            obj.Discount__c=0;
            obj.Discount_Amount__c=0;
            obj.Invoice__c=invObj.Id;
        }
        DataBase.insert(invItem);
    }
    @AuraEnabled
    public static void sendInvoiceToCustomer(String recordId)
    {
        List<String> emailList=new List<String>();
        List<Invoice__c> invoiceList=[Select Id,Name,Opportunity__r.Owner.Email,Opportunity__r.Contact__c,Opportunity__r.Line_Manager__c,Opportunity__r.Line_Manager__r.Email,Opportunity__r.Team_Lead__r.Email,Opportunity__r.Team_Lead__c,Opportunity__r.ICT_Sales_Executive__r.Email,Opportunity__r.ICT_Sales_Executive__c,Opportunity__c FROM Invoice__c WHERE id = :recordId];
        List<OpportunityContactRole> contList=[SELECT Id, Contact.Email, OpportunityId FROM OpportunityContactRole WHERE OpportunityId=:invoiceList[0].Opportunity__c AND Contact.RecordType.DeveloperName='Authorized_Signatory' AND Contact.Email!=null];
        for(OpportunityContactRole obj:contList)
        {
            emailList.add(obj.Contact.Email);
        }
        sendEmail(invoiceList[0],emailList);
    }
    public static void sendEmail(Invoice__c obj,List<String> emailList)
    {
        system.debug('entry2');
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        
        List<EmailTemplate> emailTemplate=[Select id from EmailTemplate where DeveloperName  = 'SD_template_Accept_by_customer' limit 1];       
        // Instantiate an Email object
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
        PageReference pref = page.VFPNG_Security_DepositVF;
        pref.getParameters().put('id',obj.Id);
        pref.setRedirect(true);
        Blob b ;
        if(Test.isRunningTest()) { 
         b = blob.valueOf('Unit.Test');
        } else {
          b = pref.getContent();
        }
            
        string fileName=obj.Name+'.pdf';
        system.debug('fileName= '+fileName);
        attach.setFileName(fileName);
        attach.setContentType('application/pdf');
        attach.setBody(b);
        email.setFileAttachments(new Messaging.EmailFileAttachment[]{attach});
        // Set the email template ID
        email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID
        email.setTargetObjectId(obj.Opportunity__r.Contact__c);
        email.setSaveAsActivity(false); // If you don't want to save the email as an activity
        email.setWhatId(obj.id);
        List<String> ccList=new List<String>();
        ccList.add(obj.Opportunity__r.Line_Manager__r.Email);
        ccList.add(obj.Opportunity__r.Team_Lead__r.Email);
        ccList.add(obj.Opportunity__r.Owner.Email);                
        if(obj.Opportunity__r.ICT_Sales_Executive__c!=null)
        {
            ccList.add(obj.Opportunity__r.ICT_Sales_Executive__r.Email);
        }
        if(!emailList.isEmpty())
        {
            ccList.addAll(emailList);
        }

        email.setCCAddresses(ccList);
        
        mails.add(email);
        
        // Send the email
        Messaging.SendEmailResult[] results = Messaging.sendEmail(mails); 
    }
}