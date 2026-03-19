@isTest
public class getProductBatchServiceSchedulerTest {
     @isTest
    static void testBatchExecution() {

         Test.startTest(); 
         Test.setMock(HttpCalloutMock.class, new GetProductMsHttpCalloutMock());
  String cronExp ='0 48 * * * ?'; 
  System.schedule('JobName', cronExp, new getProductBatchServiceScheduler()); 
  Test.stopTest(); 
    }
}