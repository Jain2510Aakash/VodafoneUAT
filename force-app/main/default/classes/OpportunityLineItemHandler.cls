/*
* Created By: RK	
* Date : 26-12-2023
* Test Class Name : OpportunityLineItemTriggerTest
* Last ModifiedDate : 26-12-2023
*/
public without sharing class OpportunityLineItemHandler 
{
	public static void afterInsertAction(Map<Id,OpportunityLineItem> newMap)
    {
        List<OpportunityLineItem> updatableList=[SELECT Id, Name, Quantity, TotalPrice, UnitPrice,Product2.Price_Type__c,Product2.SetUp_Fee__c, ListPrice, GST__c,
                                                 SetUp_Fee__c, Total_Amount__c, Total_Gst__c, Unit_Price__c FROM OpportunityLineItem 
                                                 WHERE Id IN :newMap.keySet()];
        System.debug('debug= '+updatableList+' '+newMap.keySet());
        for(OpportunityLineItem obj: updatableList)
        {
            System.debug('test= '+obj);
            obj.GST__c=Integer.valueOf(System.Label.Quote_GST_Percentage); 
            obj.Total_Gst__c=((obj.TotalPrice*obj.GST__c)/100).setScale(2);
            obj.Total_Amount__c=(obj.Total_Gst__c+obj.totalPrice).setScale(2);
            obj.SetUp_Fee__c=obj.Product2.SetUp_Fee__c;
            obj.Unit_Price__c=(obj.totalPrice/obj.Quantity).setScale(2);
            obj.Price_Type__c=obj.Product2.Price_Type__c;
        }
        database.update(updatableList);
    }
}