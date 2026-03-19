/*
Created By          : 
Created On          : 
@description        : 
Test Class          : ProposalRquestTriggerHandlerTest(89%)

Modification log --
Modified By         : Girikon ()
Modified On         : Dec 26, 2023
@description        : I have added the test class coverage only.
*/
public class ProposalRquestTriggerHandler 
{
    /*public static Void afterUpdateAction(List<Praposal_Request__c> newList,Map<Id,Praposal_Request__c> oldMap)
    {
        List<Id> arIds=new List<Id>();
        for(Praposal_Request__c obj:newList)       
        {
            if(obj.Status__c!=oldMap.get(obj.id).Status__c && obj.Status__c=='Accept By Line Manager')
            {
                arIds.add(obj.id);
            }
        }
        if(!arIds.isEmpty())
        {
            //sentProposalToCustomer(arIds);  
        }
    }*/
    
    @InvocableMethod(label='Sent Proposal To Customer' description='Sent Proposal to Customer with attachment')
    public static void sentProposalToCustomer(List<InputVariables> request)
    {
        List<Praposal_Request__c> reqList=[SELECT Id, Name,Opportunity__r.Team_Lead__r.Email,Opportunity__r.Team_Lead__c,Opportunity__r.ICT_Sales_Executive__r.Email,Opportunity__r.ICT_Sales_Executive__c,Opportunity__r.Owner.Email, Opportunity__r.Owner.Name,Opportunity__r.Contact__c,Opportunity__r.Contact__r.Email,Opportunity__r.Contact__r.Name, Status__c, Line_Manager__r.Name,Line_Manager__r.Email FROM Praposal_Request__c WHERE Id In: request[0].currentProposalId];
        System.debug('Record==>'+reqList[0].id);
        // Declare email Message list
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        // Get Email Template by template name   
        List<EmailTemplate> emailTemplate=[Select Id, Name, DeveloperName, FolderName, TemplateType, Subject, HtmlValue, Body, TemplateStyle, Description, Markup from EmailTemplate where DeveloperName = 'Proposal_Sent_to_Customer_VF' limit 1];
        if(!emailTemplate.isEmpty())
        {            
            for(Praposal_Request__c obj:reqList)
            {             
                List<ContentVersion> reqDods =  getVersionFiles(obj.Id);
                //string HtmlValuenew=emailTemplate[0].HtmlValue;
                //HtmlValuenew = HtmlValuenew.replace('{CustomerName}', obj.Opportunity__r.Contact__r.Name);
               // HtmlValuenew = HtmlValuenew.replace('{AccountManager}', obj.Opportunity__r.Owner.Name);                
                // Instantiate an Email object
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                if(!reqDods.isEmpty())
                {
                    // Attach files to the message
                    email.setEntityAttachments(new string [] { reqDods[0].Id });
                }
                // Set the email template ID
                email.setTemplateId(emailTemplate[0].Id); // Replace with your actual template ID
                email.setTargetObjectId(obj.Opportunity__r.Contact__c);
                email.setSaveAsActivity(true); // If you don't want to save the email as an activity
                email.setWhatId(obj.id);
                List<String> ccList=new List<String>();
                ccList.add(obj.Line_Manager__r.Email);
                ccList.add(obj.Opportunity__r.Team_Lead__r.Email);
                ccList.add(obj.Opportunity__r.Owner.Email);                
                if(obj.Opportunity__r.ICT_Sales_Executive__c!=null)
                {
                    ccList.add(obj.Opportunity__r.ICT_Sales_Executive__r.Email);
                }
                email.setCCAddresses(ccList);            
                // Set additional email parameters
                email.setSaveAsActivity(false); // If you don't want to save the email as an activity                                
                mails.add(email);  
                obj.Status__c='Sent to Customer';
            }      
            if(!mails.isEmpty())
            {
                // Send the email
                Messaging.SendEmailResult[] results = Messaging.sendEmail(mails);
                database.update(reqList);
            }
        }
    }
    
    public static List<ContentVersion> getVersionFiles(String recordId) 
    {
        try 
        {
            Set<Id> conDocIdSet = new Set<Id>();
            for(ContentDocumentLink cdlRec : [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: recordId]) 
            {
                conDocIdSet.add(cdlRec.ContentDocumentId);
            }
            return [SELECT  Id,Title,ContentDocumentId,FileType,ContentSize,FileExtension,VersionNumber,CreatedDate, FirstPublishLocationId FROM  ContentVersion   WHERE ContentDocumentId IN : conDocIdSet ORDER BY CreatedDate DESC ];
        } 
        catch (Exception e) 
        {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public class InputVariables{
        @InvocableVariable
        public List<String> currentProposalId;   
    }
}