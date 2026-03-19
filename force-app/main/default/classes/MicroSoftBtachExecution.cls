public class MicroSoftBtachExecution
{
   @AuraEnabled
   public static void runBtachClasses(String batchclass)
   {
      // do some preprocessing.
      // execute the batch here
      //Id jobId = Database.executeBatch(new BatchSync()); // optional batch size can be provides as well
      //Id JobIdsyncSubs;
      Miscrosoft_Subscription__c mSubs = Miscrosoft_Subscription__c.getValues('Batch Completion Check');

      if(batchclass == 'Sync Subscriptions')
      {
         Id jobId = Database.executeBatch(new GetOrderBtach(),1); 
         mSubs.Batch_Id__c = jobId;update mSubs;  
      }
      else if(batchclass == 'Sync Customers')
      {
          Id jobId = Database.executeBatch(new getCustomerBatch(),30);  mSubs.Batch_Id__c = jobId;update mSubs;
      }
      else if(batchclass == 'Sync Online Services Products')
      {
         Id jobId = Database.executeBatch(new getProductBatch(),40); 
         mSubs.Batch_Id__c = jobId;update mSubs;
         
      }
      else if(batchclass == 'Sync Software Products')
      {
         Id jobId = Database.executeBatch(new getProductSoftwareBatch(),40); 
         mSubs.Batch_Id__c = jobId;update mSubs;
      }
      
   }

   @AuraEnabled
   public static Boolean getCustomeSettingFieldValue(){
      try 
      {
          
         Miscrosoft_Subscription__c mSubs = Miscrosoft_Subscription__c.getValues('Batch Completion Check'); //this is custom setting.
         system.debug('mSubs.Batch_Id__c' + mSubs.Batch_Id__c);
          if( mSubs.Batch_Id__c !=Null )
         {
            list<AsyncApexJob>  joId =[select id from AsyncApexJob  where (Status ='Completed' OR Status ='Failed') AND Id =: mSubs.Batch_Id__c];
            system.debug('joIdjoId' + joId);
             if(!joId.isempty())
            {
               mSubs.Batch_Id__c = '';update mSubs; return true;
            }
            else {
               return false;
            }

         }
            
      }
       catch (Exception e) {throw new AuraHandledException(e.getMessage()); }

      return null;
   }
}