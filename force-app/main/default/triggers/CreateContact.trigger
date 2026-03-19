//Create contact trigger
/*
* Created By: RK	
* Date : 26-12-2023
* Test Class Name : CreateContactTest
* Last ModifiedDate : 26-12-2023
*/
trigger CreateContact on Apttus__APTS_Agreement__c (after update) 
{
    List<Contact> newContacts = new List<Contact>();
    Id authorizedSignatoryRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Contact' AND DeveloperName = 'Authorized_Signatory' LIMIT 1].Id;
    String oppId;
    for (Apttus__APTS_Agreement__c obj : Trigger.new) 
    {
           system.debug('new value = '+obj.Apttus__Related_Opportunity__c +' '+obj.Authorized_signer_name__c);
        Apttus__APTS_Agreement__c oldObj = Trigger.oldMap.get(obj.Id);     
                system.debug('old value = '+oldObj.Apttus__Related_Opportunity__c+' '+oldObj.Authorized_signer_name__c);
        if (
            ((obj.Authorized_signer_name__c != oldObj.Authorized_signer_name__c && oldObj.Authorized_signer_name__c==null)
             || (obj.Authorized_Signer_Mobile__c != oldObj.Authorized_Signer_Mobile__c && oldObj.Authorized_Signer_Mobile__c ==null) 
             || (obj.Authorized_Signer_Email__c != oldObj.Authorized_Signer_Email__c && oldObj.Authorized_Signer_Email__c==null)
             || (obj.Authorized_signer1_name__c != oldObj.Authorized_signer1_name__c && oldObj.Authorized_signer1_name__c==null)
             || (obj.Authorized_Signer1_Mobile__c != oldObj.Authorized_Signer1_Mobile__c && oldObj.Authorized_Signer1_Mobile__c==null)
             || (obj.Authorized_Signer1_Email__c != oldObj.Authorized_Signer1_Email__c && oldObj.Authorized_Signer1_Email__c==null))
            && obj.Apttus__Related_Opportunity__c!=null
        )
        {          
            oppId=obj.Apttus__Related_Opportunity__c;
            if(String.isNotBlank(obj.Authorized_signer_name__c))
            {
                Contact newContact = new Contact();
                newContact.LastName = String.valueOf(obj.Authorized_signer_name__c);
                newContact.Phone = String.valueOf(obj.Authorized_Signer_Mobile__c);
                newContact.Email = String.valueOf(obj.Authorized_Signer_Email__c);
                newContact.Title = String.valueOf(obj.Authorized_Signer_Designation__c);
                newContact.RecordTypeId = authorizedSignatoryRecordTypeId; 
                newContact.AccountId = obj.Apttus__Account__c; // Map the AccountId from Agreement to Contact
                newContacts.add(newContact);
            }
            if(String.isNotBlank(obj.Authorized_signer1_name__c))
            {
                Contact newContact = new Contact();
                newContact.LastName = String.valueOf(obj.Authorized_signer1_name__c);
                newContact.Phone = String.valueOf(obj.Authorized_Signer1_Mobile__c);
                newContact.Email = String.valueOf(obj.Authorized_Signer1_Email__c);
                newContact.Title = String.valueOf(obj.Authorized_Signer1_Designation__c);
                newContact.RecordTypeId = authorizedSignatoryRecordTypeId; 
                newContact.AccountId = obj.Apttus__Account__c; // Map the AccountId from Agreement to Contact
                newContacts.add(newContact);
            }            
        }
    }    
    if(!newContacts.isEmpty()) 
    {
        insert newContacts;
        List<OpportunityContactRole> oppRoleList=new List<OpportunityContactRole>();
        for(Contact obj:newContacts)
        {
            OpportunityContactRole oppRole=new OpportunityContactRole();
            oppRole.OpportunityId=oppId;
            oppRole.ContactId=obj.Id;
            oppRole.Role='Authorized Signatory';
            oppRoleList.add(oppRole);
        }
        if(!oppRoleList.isEmpty())
        {
            database.insert(oppRoleList);
        }
    }
}