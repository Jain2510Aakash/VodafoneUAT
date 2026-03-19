/*
Created By          : 
Created On          : 
@description        : 
Test Class 			: CustomFileUploadLWCCtrl(82%)

Modification log --
Modified By         : 
Modified On         : 
@descrption         : 
*/
public without sharing class CustomFileUploadLWCCtrl {

    @AuraEnabled
    public static Boolean checkFileUploaded(string recordId)
    {
        List<Opportunity> oppList=[SELECT Id,SignOff_File_Uploaded__c FROM Opportunity WHERE Id=: recordId AND SignOff_File_Uploaded__c=false];
        return oppList.isEmpty();
    }
    @AuraEnabled
    public static List<ContentVersion> uploadFile(Id idParent, String fileData) {
        System.debug('idParent>>>>'+idParent);
        System.debug('json==>'+fileData);
        List<Opportunity> getOpp=[SELECT Id,AccountId FROM Opportunity WHERE Id=:idParent AND AccountId!=null];
        List<Modal> wrapModal = (List<Modal>)JSON.deserialize(fileData, List<Modal>.class);
        List<ContentVersion> contentList = new List<ContentVersion>();
        if(wrapModal != null && idParent != Null)
        {
            for(Modal m:wrapModal)
            {
                  // Decoding base64Data
                    //base64Data = EncodingUtil.urlDecode(fl.base64, 'UTF-8');
                            
                    // inserting file
                    System.debug('parent Id>>>>'+m.fileData.recordId);
                    //string base64Data = EncodingUtil.urlDecode(m.fileData.base64, 'UTF-8');
                    ContentVersion cv = new ContentVersion();
                    cv.Title = m.fileData.fileName;
                    cv.PathOnClient =m.fileData.fileName;
                    //cv.FirstPublishLocationId = m.fileData.recordId;
                    cv.VersionData =EncodingUtil.base64Decode(m.fileData.base64);

                    // EncodingUtil.base64Decode(EncodingUtil.urlDecode(m.fileData.base64, 'UTF-8'));
                    cv.IsMajorVersion = true;
                    contentList.add(cv);
            }
        }
       
        if(!contentList.isEmpty())
        {
            Database.insert(contentList);
            List<ContentVersion> versionLIst=[SELECT ContentDocumentId FROM ContentVersion WHERE Id IN :contentList];
            List<ContentDocumentLink> cdl = new List<ContentDocumentLink>();
            for(ContentVersion obj:versionLIst)
            {
                ContentDocumentLink cdlObj = new ContentDocumentLink();
                cdlObj.LinkedEntityId=idParent;
                cdlObj.ContentDocumentId=obj.ContentDocumentId;
                cdlObj.ShareType = 'V';
                cdl.add(cdlObj);
                if(!getOpp.isEmpty())
                {
                    ContentDocumentLink cdlObj1 = new ContentDocumentLink();
                    cdlObj1.LinkedEntityId=getOpp[0].AccountId;
                    cdlObj1.ContentDocumentId=obj.ContentDocumentId;
                    cdlObj1.ShareType = 'V';
                    cdl.add(cdlObj1);
                }
            }
            Database.insert(cdl);
            Opportunity oppObj=new Opportunity();
            oppObj.Id=idParent;
            oppObj.SignOff_File_Uploaded__c=true;
            Database.update(oppObj);
            return contentList;
        }    
        return null;
    }


    public class Modal
    {
        @AuraEnabled public String fileName {get;set;}
        @AuraEnabled public FileDate fileData {get;set;}
    }

    public class FileDate
    {
        @AuraEnabled public String filename {get;set;}
        @AuraEnabled public String base64 {get;set;}
        @AuraEnabled public String recordId {get;set;}
    }

    @AuraEnabled
  public static String uploadFile1(String base64, String filename, String recordId) {
        ContentVersion cv = createContentVersion(base64, filename);
        ContentDocumentLink cdl = createContentLink(cv.Id, recordId);
        if (cv == null || cdl == null) { return null; }
        return cdl.Id;
  }
  /*
   * @method createContentVersion() [private]
   * @desc Creates a content version from a given file's base64 and name
   * 
   * @param {String} base64 - base64 string that represents the file
   * @param {String} filename - full file name with extension, i.e. 'products.csv'
   * 
   * @return {ContentVersion} - returns the newly created ContentVersion, or null
   *   if there was an error inserting the record
   */
  private static ContentVersion createContentVersion(String base64, String filename) {
    ContentVersion cv = new ContentVersion();
    cv.VersionData = EncodingUtil.base64Decode(base64);
    cv.Title = filename;
    cv.PathOnClient = filename;
    try {
      insert cv;
      return cv;
    } catch(DMLException e) {
      System.debug(e);
      return null;
    }
  }

   /*
   * @method createContentLink() [private]
   * @desc Creates a content link for a given ContentVersion and record
   * 
   * @param {String} contentVersionId - Id of the ContentVersion of the file
   * @param {String} recordId - Id of the record you want to attach this file to
   * 
   * @return {ContentDocumentLink} - returns the newly created ContentDocumentLink, 
   *   or null if there was an error inserting the record
   */
  private static ContentDocumentLink createContentLink(String contentVersionId, String recordId) {
              if (contentVersionId == null || recordId == null) { return null; }
    ContentDocumentLink cdl = new ContentDocumentLink();
    cdl.ContentDocumentId = [
      SELECT ContentDocumentId 
      FROM ContentVersion 
      WHERE Id =: contentVersionId
    ].ContentDocumentId;
    cdl.LinkedEntityId = recordId;
    // ShareType is either 'V', 'C', or 'I'
    // V = Viewer, C = Collaborator, I = Inferred
    cdl.ShareType = 'V';
    try {
      insert cdl;
      return cdl;
    } catch(DMLException e) {
      System.debug(e);
      return null;
    }
  }
}