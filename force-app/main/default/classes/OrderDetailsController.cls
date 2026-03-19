/* 
Created By          : Girikon (Mohd Sahil)
Created On          : Oct 12, 2023
@description        : This class is a controller class for orderDetails LWC and this class used to retrieve the all subscription line item when click on the order Id on order screen.
Test Class          : OrderDetailsControllerTest (Coverage: 77%)

Modification log --
Modified By         : 
Modified On         : 
*/
public with sharing class OrderDetailsController {
  
    @AuraEnabled
    public static List<Subscription_Line_Item__c> getAllSubscriptionLineItem(String orderId){
        List<Subscription_Line_Item__c> lineItem = new List<Subscription_Line_Item__c>();
        try {
            if(orderId != Null && orderId != '')
            {
                lineItem = [SELECT Id, Name , Total_Price__c ,Full_Name__c, Billing_Frequency__c , Quantity__c , Unit_Price__c , Term_Duration__c , Category__c 
                            FROM Subscription_Line_Item__c
                            Where Subscription__c =:orderId];
            }            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return lineItem;
    }
}