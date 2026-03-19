public without sharing class uploadFileDetails 
{
        // This is use for get all attachment. Call from displayUpload File LWC
     @AuraEnabled
    public static List<DocumentsWrapper> getAttachments(List<String> docIds)
    {
        //screenName=screenName+'%';
        system.debug('docIds= '+docIds);
        List<ContentDocumentLink> conDocList = new List<ContentDocumentLink>();
        conDocList = [SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.FileType, ContentDocument.Description,ContentDocument.createddate FROM ContentDocumentLink WHERE LinkedEntityId IN : docIds ];
        Map<Id, ContentDocumentLink> links = new Map<Id, ContentDocumentLink>();
        for(ContentDocumentLink link : conDocList) 
        {
            links.put(link.ContentDocumentId, link);
        }
        List<ContentVersion> contentVersions = [SELECT Id,FileType, ContentDocumentId, IsLatest,lastmodifieddate FROM ContentVersion WHERE  ContentDocumentId IN :links.keySet()];
        Map<Id, ContentVersion> versions = new Map<Id, ContentVersion>();
        for(ContentVersion cv : contentVersions)
        {
            versions.put(cv.ContentDocumentId, cv);
        }
        List<uploadFileDetails.DocumentsWrapper> files = new List<uploadFileDetails.DocumentsWrapper>();
        for(Id conDocLink : links.keySet()) 
        {
            uploadFileDetails.DocumentsWrapper docWrap = new uploadFileDetails.DocumentsWrapper();
            docWrap.doc = links.get(conDocLink);
            docWrap.ver = versions.get(conDocLink);
            // docWrap.verified = versions.get(conDocLink).Is_Verified__c;
            // docWrap.verifiedBy = versions.get(conDocLink).Verified_By__c;
            // docWrap.verifiedByName = versions.get(conDocLink).Verified_By__r.Name;
            files.add(docWrap);
        }
        return files;
    }
   

    // This is use for get all attachment. Call from displayUpload File LWC
    @AuraEnabled
    public static List<ContentDocumentLink> getAttachmentsA(List<String> docIds)
    {
        //type=type+'%';
        system.debug('type : '+docIds);
        String userId = UserInfo.getUserId();
        List<ContentDocumentLink> conDocList = new List<ContentDocumentLink>();
        //conDocList = [SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.FileType, ContentDocument.Description,ContentDocument.Createddate FROM ContentDocumentLink WHERE LinkedEntityId ='0030T00000OEkaKQAT'  AND ContentDocumentId IN :docIds];
        conDocList = [SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.FileType, ContentDocument.Description,ContentDocument.Createddate FROM ContentDocumentLink WHERE ContentDocumentId IN :docIds];
        system.debug('conDocList : '+ conDocList);
        return conDocList;
    }
    
    //This is use to delete this file. Call from displayUpload File LWC
    @AuraEnabled
    public static void deleteFile(String docId)
    {
        list<ContentDocument> lstDocs = [SELECT Id FROM ContentDocument WHERE Id =: docId ];
        if(!lstDocs.isEmpty())
        {
            Delete lstDocs;
        }
    }
    //This is use to update file name. Call from displayUpload File LWC
    @AuraEnabled 
    public static void updateFileDetails(ContentDocument doc,ContentVersion ver)
    {
        if(doc!=null)
        {
            update doc;
        }
        if(ver!=null)
        {
            update ver;
        }
    }
   
    
    public class DocumentWrapper 
    {
        @AuraEnabled
        public String docId { get; set; }
        @AuraEnabled
        public String relatedName { get; set; }
    }

    public class DocumentsWrapper 
    {
        @AuraEnabled
        public ContentDocumentLink doc;
        @AuraEnabled
        public ContentVersion ver;
    }       
}