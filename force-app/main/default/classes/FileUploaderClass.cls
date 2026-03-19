public without sharing class FileUploaderClass {
    /*
   * @method uploadFile() 
   * @desc Creates a content version from a given file's base64 and name
   * 
   * @param {String} base64 - base64 string that represents the file
   * @param {String} filename - full file name with extension, i.e. 'products.csv'
   * @param {String} recordId - Id of the record you want to attach this file to
   * 
   * @return {ContentVersion} - returns the created ContentDocumentLink Id if the
   *   upload was successful, otherwise returns null
   */
    @AuraEnabled
  public static String uploadFile(Id idParent, String base64, String filename) {
    System.debug('uploder method call>>>>');
        ContentVersion cv = createContentVersion(base64, filename);
        System.debug('uploder method call 1>>>>'+cv.ContentDocumentId);
        ContentDocumentLink cdl = createContentLink(cv.Id, cv.Title, idParent);
        System.debug('uploder method call 2>>>>');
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
    cv.Title = 'SD Payment receipt';
    cv.PathOnClient = filename;
    try {
      insert cv;
        ID conDocument = [Select ContentDocumentID from ContentVersion where ID=:cv.ID].ContentDocumentID;
        system.debug('conDocument='+conDocument);
      //system.debug('File size after insert>>>'+cv.ContentSize);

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
  private static ContentDocumentLink createContentLink(String contentVersionId, String contentVersionTitle, Id idParent) {
    System.debug('Content version call>>'+contentVersionId);
              if (contentVersionId == null || idParent == null) { return null; }
    ContentDocumentLink cdl = new ContentDocumentLink();
    cdl.ContentDocumentId = [
      SELECT ContentDocumentId 
      FROM ContentVersion 
      WHERE Id =: contentVersionId
    ].ContentDocumentId;
      System.debug('ContentDocumentId=='+cdl.ContentDocumentId);
    cdl.LinkedEntityId = idParent;
    // ShareType is either 'V', 'C', or 'I'
    // V = Viewer, C = Collaborator, I = Inferred
    cdl.ShareType = 'V';
    try {
      insert cdl;
      System.debug('cdl record id after insert>>>'+cdl.Id);
      System.debug('idParent>>>'+idParent);
      AggregateResult[] lstAttachment = [SELECT  SUM(ContentDocument.ContentSize)
                                    FROM ContentDocumentLink
                                    WHERE LinkedEntityId =: idParent];

      /********************Adding code here by prashnat sharma***********/
      //After saved the Content Verison, get the ContentDocumentId
//ContentVersion conDocument = [SELECT Title,ContentDocumentId FROM ContentVersion WHERE Id =:contentVersionId].ContentDocumentId;
//System.debug('conDocument.Title>>'+conDocument.Title);
      
    System.debug('ContentDocument.Title>>>'+ContentDocument.Title);
    AggregateResult[] lstAttachment1 = [SELECT  SUM(ContentDocument.ContentSize)
                                    FROM ContentDocumentLink
                                    WHERE LinkedEntityId =: idParent];// and 
                                    //ContentDocument.Title = 'SD Payment receipt']; 
                                    
    System.debug('Results>>'+lstAttachment1);
    if(lstAttachment1.size() > 0){ 
        System.debug('Results1>>'+lstAttachment1.size());
        Double size = (Double) lstAttachment1[0].get('expr0');
        System.debug('Results2>>'+size);
        if(size > 2097152){
          System.debug('File size is greater then 2 MB');
        }else{
          System.debug('File size is lesser then 2 MB');
        }
    }

      /*****************************************************************/                              
      System.debug('lstAttachment.size()>>>'+lstAttachment.size());                             
      return cdl;
    } catch(DMLException e) {
      System.debug(e);
      return null;
    }
  }
      // Method to estimate file size
    public static Integer estimateFileSize(Blob fileBlob) {
        // Convert size from bytes to kilobytes
        return fileBlob.size() / 1024;
    }

    // Method to check if the file size is within limit (2 MB)
    public static Boolean isFileSizeWithinLimit(Blob fileBlob) {
        return estimateFileSize(fileBlob) <= 2048; // 2 MB in kilobytes
    }
    @AuraEnabled
    public static string checkFileUpload(string recordId){
        Invoice__c ObjInvoice = new Invoice__c();
        ObjInvoice = [SELECT Id, Name, File_Uploaded__c FROM Invoice__c where Id=:recordId];
        ObjInvoice.File_Uploaded__c = true;
        update ObjInvoice;
        return 'success';
    }
    @AuraEnabled
    public static Boolean checkFileUploadOrNot(string recordId){
        Invoice__c ObjInvoice = new Invoice__c();
        ObjInvoice = [SELECT Id, Name, File_Uploaded__c FROM Invoice__c where Id=:recordId];
        return ObjInvoice.File_Uploaded__c;
    }
}