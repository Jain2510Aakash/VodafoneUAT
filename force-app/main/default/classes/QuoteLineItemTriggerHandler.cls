public class QuoteLineItemTriggerHandler 
{
	public static void beforeInsertAction(List<QuoteLineItem> newList)
    {
        Set<Id> productIds=new Set<Id>();
        for(QuoteLineItem obj: newList)
        {
            productIds.add(obj.Product2Id);
        }
        
        Map<Id,Product2> objMap=new Map<Id,Product2>([Select Id,SetUp_Fee__c FROM Product2 WHERE Id In :productIds AND SetUp_Fee__c!=null]);
        for(QuoteLineItem obj: newList)
        {
            obj.GST__c=Integer.valueOf(System.Label.Quote_GST_Percentage); 
            obj.Total_Gst__c=((obj.totalPrice*obj.GST__c)/100).setScale(2);
            obj.Total_Amount__c=(obj.Total_Gst__c+obj.totalPrice).setScale(2);
            obj.SetUp_Fee__c=objMap.containsKey(obj.Product2Id)?objMap.get(obj.Product2Id).SetUp_Fee__c:0;            
            obj.Unit_Price__c=(obj.totalPrice/obj.Quantity).setScale(2);
        }
    }
}