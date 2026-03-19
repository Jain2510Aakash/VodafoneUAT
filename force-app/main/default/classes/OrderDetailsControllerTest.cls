/*
Created By          : Girikon (Mohd Sahil)
Created On          : Nov 16, 2023
@description        : This class covered OrderDetailsController.

Modification log --
Modified By         : 
Modified On         : 
@descrption         : 
*/
@isTest
public class OrderDetailsControllerTest {
    
    @IsTest
    static void testGetAllSubscriptionLineItem(){
        
        List<Subscription_Line_Item__c> subsList = new List<Subscription_Line_Item__c>();
        Subscription__c sub=new Subscription__c();
        Insert sub;
        
        Subscription_Line_Item__c subLine = new Subscription_Line_Item__c();
        subLine.Subscription__c = sub.Id;
        subLine.Name = 'Test Subs';
        subLine.Actual_Start_Date__c = System.today();
        subLine.Billing_Frequency__c = 'Annual';
        subLine.Term_Duration__c = 'P1Y';
        subLine.Unit_Price__c =10;
        subLine.Billing_Cycle_Start_Date__c=  system.today();
        subLine.Quantity__c=  2;
        subsList.add(subLine);
        
        if(!subsList.isEmpty())
        {
            Insert subsList;
        }
        
        Test.startTest();
        List<Subscription_Line_Item__c> testList = OrderDetailsController.getAllSubscriptionLineItem(sub.Id);
        System.assertEquals(testList[0].Name, 'Test Subs');
        Test.stopTest();
        
    }
    
    
}