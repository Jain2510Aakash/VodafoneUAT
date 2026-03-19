public class BillingInvoicesController{
    @AuraEnabled
    public static List<Billing_Invoice__c> getAllInvoices(String accountId){
        List<Billing_Invoice__c> lstBillingInvoice = new List<Billing_Invoice__c>();
        try {
            if(accountId != Null && accountId != ''){
                lstBillingInvoice = [Select Id, Name, Is_Active__c,Product_Name__c, Billing_Frequency__c,Subscription_Line_Item__c,Term_Duration__c, Billing_End_Date__c,
                             Billing_Start_Date__c,Quantity__c, Billing_Price__c, Account__c From Billing_Invoice__c
                             Where Account__c =: accountId and( (Billing_Start_Date__c = THIS_YEAR  and Billing_End_Date__c  = NEXT_FISCAL_YEAR  and Billing_Frequency__c ='Annual') or (Billing_Start_Date__c= THIS_MONTH  and Billing_End_Date__c  = THIS_MONTH  and Billing_Frequency__c ='Monthly') OR  ( Billing_Frequency__c = 'Triennial' and Billing_Start_Date__c = THIS_YEAR ) OR (Billing_Frequency__c ='one_time' ) ) And Is_Active__c = true order by Name DESC];
                  system.debug('===============lstBillingInvoice===='+lstBillingInvoice);           
            }
           
        }catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return lstBillingInvoice;
    }
}