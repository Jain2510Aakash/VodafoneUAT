/*
Created By          : Girikon (Mohd Sahil)
Created On          : Oct 3, 2023
@description        : This class is a controller class for mySubscription, Subscriptions, MyOrders and orders LWC and this class used to retrieve the all subscription and subscription line items list.
Test Class          : MySubscriptionControllerTest (82%)

Modification log --
Modified By         : 
Modified On         : 
*/
public without sharing class MySubscriptionController
 {

    @AuraEnabled
    public static List<Subscription_Line_Item__c> getSubscriptionLineItem(String accountId, String status, Boolean termDuration){
        List<Subscription_Line_Item__c> lineItem = new List<Subscription_Line_Item__c>();
        String query = 'SELECT Id , Name , Account__c , Is_Trail__c , Auto_Renew__c , Full_Name__c , Status__c, Contact__c , Subscription__c , SubscriptionId__c, Quantity__c , Term_Duration__c , Billing_Frequency__c , Category__c , Billing_Cycle_End_Date__c FROM Subscription_Line_Item__c Where Account__c =';
        try {
            if(!String.isEmpty(accountId))
            {
                // lineItem = [SELECT Id , Name , Account__c , Is_Trail__c , Auto_Renew__c , Full_Name__c , Status__c, Contact__c , Subscription__c , SubscriptionId__c, Quantity__c , Term_Duration__c , Billing_Frequency__c , Category__c , Billing_Cycle_End_Date__c
                //             FROM Subscription_Line_Item__c
                //             Where Account__c =:accountId ORDER BY CreatedDate DESC];
                query += '\'' + string.escapesingleQuotes(accountId) + '\'';
            }
            if(status != 'All')
            {
                query +=' AND Status__c = \'' + string.escapesingleQuotes(status) + '\'';
                System.debug('Query With status==>'+query);
            }

            if(termDuration)
            {
                String term = 'One Time';
                query +=' AND Term_Duration__c = \'' + string.escapesingleQuotes(term) + '\'';
                System.debug('Query With term==>'+query);
            }

            lineItem = Database.query(query + 'ORDER BY CreatedDate DESC');
            return lineItem;
           
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }

//return null;
    }

    //Created by Mohd Sahil 17 Oct 2023.
    @AuraEnabled
    public static List<Subscription_Line_Item__c> allSubscriptionLineItem(String userId, String searchParam, String status, Boolean termDuration)
    {
        
        String query='SELECT Id , Name , Is_Trail__c , Full_Name__c, Account__r.Name , Auto_Renew__c, Billing_Cycle_Start_Date__c, Billing_Cycle_End_Date__c, Contact__c , Subscription__c ,Status__c, Quantity__c , Term_Duration__c , Billing_Frequency__c , Category__c, SubscriptionId__c FROM Subscription_Line_Item__c Where Account__r.ParentId =';
       // String filter = '';
        String likeParam = '%'+searchParam+'%';
        List<Subscription_Line_Item__c> lineItem = new List<Subscription_Line_Item__c>();
        try {
                if(!String.isEmpty(userId))
                {
                    String accId=[Select AccountId from User where id =:userId].AccountId;
                    query += '\'' + string.escapesingleQuotes(accId) + '\'';
                    System.debug('Query With Parent account==>'+query);
                }
                if(!String.isEmpty(searchParam))
                {
                    query +=' AND Account__r.Name like \'' + string.escapesingleQuotes(likeParam) + '\'';
                    System.debug('Query With search==>'+query);
                }
                if(status != 'All')
                {
                    query +=' AND Status__c = \'' + string.escapesingleQuotes(status) + '\'';
                    System.debug('Query With status==>'+query);
                }
                if(termDuration)
                {
                    String term = 'One Time';
                    query +=' AND Term_Duration__c = \'' + string.escapesingleQuotes(term) + '\'';
                    System.debug('Query With term==>'+query);
                }

                lineItem = Database.query(query + 'ORDER BY CreatedDate DESC');
                System.debug('date==>'+lineItem);
        } catch (Exception e) {
            system.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }

        return lineItem;
    }

    //Created by Mohd Sahil 12 Oct 2023.
    @AuraEnabled
    public Static List<Subscription__c> orders(String accountId){
        System.debug('orders method');
        list<Subscription__c> subslist;
        try
         {
            if(accountId != Null && accountId != '')
            {
                subslist =[SELECT Id, Name , CreatedDate , Billing_Frequency__c,Number_of_Items__c, Total_price_of_all_items__c, (Select Status__c From Subscription_line_Items__r) 
                        FROM Subscription__c
                        Where Account__c =: accountId AND Number_of_Items__c != 0 ORDER BY Name DESC];
            }
        } 
        catch (Exception e)
        {
            throw new AuraHandledException(e.getMessage());
        }
      return  subslist;
    }

    //Created by Mohd Sahil 17 Oct 2023.
    @AuraEnabled
    public static List<Subscription__c> allOrders(String userId, String searchParam)
    {
        
        String query='SELECT Id, Name ,Account__r.Name, CreatedDate , Billing_Frequency__c,Number_of_Items__c, Total_price_of_all_items__c,(Select Status__c From Subscription_line_Items__r)  FROM Subscription__c Where Number_of_Items__c != 0 AND Account__r.ParentId=';
       // String filter = '';
        String likeParam = '%'+searchParam+'%';
        List<Subscription__c> subsItem = new List<Subscription__c>();
        try {
                if(!String.isEmpty(userId))
                {
                    String accId=[Select AccountId from User where id =:userId].AccountId;
                    query += '\'' + string.escapesingleQuotes(accId) + '\'';
                    System.debug('Query With Parent account==>'+query);
                }
                if(!String.isEmpty(searchParam))
                {
                    query +=' AND Account__r.Name like \'' + string.escapesingleQuotes(likeParam) + '\'';
                    System.debug('Query With search==>'+query);
                }

                subsItem = Database.query(query + 'ORDER BY Name DESC');
                System.debug('date==>'+subsItem);
        } catch (Exception e) {
            system.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }

        return subsItem;
    }
    //Created by Mohd Sahil 25 Oct 2023.
    @AuraEnabled
    public static ManageSubsWrapper manageSubscriptionValidation(String subsLineItemId){
        List<Subscription_Line_Item__c> lineItem = new List<Subscription_Line_Item__c>();
        ManageSubsWrapper modal = new ManageSubsWrapper(); // wrapper class
        try 
        {
            if(!String.isEmpty(subsLineItemId))
            {
                lineItem = [SELECT Id , Name, Quantity__c , scheduled_Next_Billing_Cycle__c, scheduled_Next_End_Date__c, scheduled_Next_Quantity__c,
                            scheduled_Next_Term_Duration__c,Product__r.Supported_Billing_Frequency__c, 
                            Unit_Price__c ,Is_Trail__c,Product__r.Minimum_Quantity__c ,Account__r.BillingCountryCode,
                            Account__r.ParentId , CatalogItemId_AU__c,Auto_Renew__c, CatalogItemId__c, Term_Duration__c , 
                            SubscriptionId__c , Status__c , Billing_Frequency__c , Category__c , Billing_Cycle_Start_Date__c,
                            Billing_Cycle_End_Date__c, Account__r.Microsoft_ID__c,friendlyName__c
                            FROM Subscription_Line_Item__c
                            Where Id =:subsLineItemId  limit 1]; //AND SubscriptionId__c != Null
                 date lastDateofMonth =  getDates(lineItem[0].Billing_Cycle_Start_Date__c);         
                //**Calculate days...
                Integer trialDate = (Date.valueOf(lineItem[0].Billing_Cycle_Start_Date__c)).daysBetween(Date.valueOf(lastDateofMonth));

                Integer cancelWindowDate = (Date.valueOf(lineItem[0].Billing_Cycle_Start_Date__c)).daysBetween(Date.valueOf(lineItem[0].Billing_Cycle_End_Date__c));


                // Date myDate = lineItem[0].Billing_Cycle_End_Date__c+1; // this is new renewal date.
                // Datetime myDatetime = Datetime.newInstance(myDate.year(), myDate.month(), myDate.day());
                // String renewalDate = myDatetime.format('EEEE, MMMM d, yyyy');

                // Date expireDate = lineItem[0].Billing_Cycle_End_Date__c; // this is Expire date.
                // Datetime myDatetime1 = Datetime.newInstance(expireDate.year(), expireDate.month(), expireDate.day());
                // String  expireDateFormate= myDatetime1.format('EEEE, MMMM d, yyyy');

                
                // Date cancelDate = lineItem[0].Billing_Cycle_Start_Date__c + 7; // this is cancel date if days > 7.
                // Datetime myDatetime2 = Datetime.newInstance(cancelDate.year(), cancelDate.month(), cancelDate.day());
                // String  cancelDateFormate= myDatetime2.format('EEEE, MMMM d, yyyy');

                modal.name = lineItem[0].Name;
                modal.id = lineItem[0].Id;
                modal.autoRenew = lineItem[0].Auto_Renew__c;
                modal.quantity = lineItem[0].Quantity__c;
                modal.subscritptionId = lineItem[0].SubscriptionId__c;
                modal.status = lineItem[0].Status__c;
                //modal.billingFrq = lineItem[0].Billing_Frequency__c;
                modal.category = lineItem[0].Category__c;
                modal.termDuration = lineItem[0].Term_Duration__c;
                modal.microsoftId = lineItem[0].Account__r.Microsoft_ID__c;
                modal.catalogeId = lineItem[0].CatalogItemId__c;
                modal.customerCountry = lineItem[0].Account__r.BillingCountryCode;
                modal.customerParentId = lineItem[0].Account__r.ParentId;
                modal.catalogeId_AU = lineItem[0].CatalogItemId_AU__c;
                modal.isTrail = lineItem[0].Is_Trail__c;
                modal.unitPrice = lineItem[0].Unit_Price__c;
                modal.minimumQuantity = lineItem[0].Product__r.Minimum_Quantity__c;
                modal.scheduleNextBilling = lineItem[0].scheduled_Next_Billing_Cycle__c;
                modal.scheduleNextDate = lineItem[0].scheduled_Next_End_Date__c;
                modal.scheduleNextTerm = lineItem[0].scheduled_Next_Term_Duration__c;
                modal.scheduleNextQuantity = lineItem[0].scheduled_Next_Quantity__c;
                modal.renewDate = lineItem[0].Auto_Renew__c == true ? 'Renews on '+ getFormatedDates(lineItem[0].Billing_Cycle_End_Date__c+1):'Expire on '+ getFormatedDates(lineItem[0].Billing_Cycle_End_Date__c);//expireDateFormate;
                modal.billingFrq = lineItem[0].Billing_Frequency__c;
                modal.friendlyName = lineItem[0].friendlyName__c;
                List<String> ls2 = new List<String>();
                  ls2.add(modal.billingFrq);
                modal.billingOptions=makeOption(ls2);
                // if(modal.termDuration =='P1M')
                // {
                //   modal.billingFrq = 'Monthly';
                //   List<String> ls2 = new List<String>();
                //   ls2.add('Monthly');
                //   modal.billingOptions=makeOption(ls2);
                // }
                // else if(modal.termDuration =='P1Y')
                // {
                //   if(lineItem[0].Product__r.Supported_Billing_Frequency__c != Null)
                //   {
                //     string str1=lineItem[0].Product__r.Supported_Billing_Frequency__c.replace('Triennial', '');
                //     List<String> ls2 =str1.split(';');
                //     modal.billingOptions=makeOption(ls2);
                //     modal.billingFrq = modal.billingOptions[0].label;
                //   }
                //   else
                //   {
                //     modal.billingFrq = lineItem[0].Billing_Frequency__c;
                //     List<String> ls2 = new List<String>();
                //     ls2.add(modal.billingFrq);
                //     modal.billingOptions=makeOption(ls2);
                //   }
                // }
                // else if(modal.termDuration =='P3Y'){
                //     if(lineItem[0].Product__r.Supported_Billing_Frequency__c != Null)
                //     {
                //         string str1=lineItem[0].Product__r.Supported_Billing_Frequency__c;
                //         List<String> ls2 =str1.split(';');
                //         modal.billingOptions=makeOption(ls2);
                //         modal.billingFrq = modal.billingOptions[0].label;
                //     }
                //     else
                //     {
                //       modal.billingFrq = lineItem[0].Billing_Frequency__c;
                //       List<String> ls2 = new List<String>();
                //       ls2.add(modal.billingFrq);
                //       modal.billingOptions=makeOption(ls2);
                //     }
                // }
                // else if(modal.termDuration =='One Time')
                // {
                //     modal.billingFrq = 'one_time';
                //     List<String> ls2 = new List<String>();
                //     ls2.add('one_time');
                //     modal.billingOptions=makeOption(ls2);
                // }

                if(modal.isTrail)
                {
                    modal.flag = true; // trail windows off.
                }

                if(lineItem[0].Billing_Cycle_End_Date__c == date.today())
                {
                    modal.flag = false; // trail on.
                    modal.incQtyFlag = false; // You can decrease & increase the quantity.
                }
                else if(lineItem[0].Billing_Cycle_Start_Date__c + 7 >= date.today())
                {
                    modal.flag = false; // trail on.
                    modal.incQtyFlag = false; // You can decrease & increase the quantity.
                    modal.cancelDate = modal.isTrail? '':'Cancel until ' + getFormatedDates(lineItem[0].Billing_Cycle_Start_Date__c + 7);//cancelDateFormate;
                }
                else
                {
                    modal.flag = true; // trail off.
                    modal.incQtyFlag = true; // You can't decrease the quantity.
                    modal.cancelDate = modal.isTrail? '':'Cancel on ' + getFormatedDates(lineItem[0].Billing_Cycle_End_Date__c); //expireDateFormate;     

                }
               
               // modal.cancelDate = dt1 <= 7 ? 'Cancel until ' + cancelDateFormate : 'Cancel on ' + expireDateFormate;
                return modal;
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage()+e.getLineNumber());
        }

        return null;
    }

    public static date getDates(date dt)
    {
        Date selectedDate =  dt; //Give your date
        Date firstDate = selectedDate.toStartOfMonth();
        Date lastDate = firstDate.addDays(date.daysInMonth(selectedDate.year() , selectedDate.month())  - 1);
        system.debug(firstDate  + ' **** ' +lastDate );
        return lastDate;
    }

    public static List<WrapperOption> makeOption(List<String> strList)
    {
        List<WrapperOption> objList=new List<WrapperOption>();
        for(string obj:strList)
        {
            WrapperOption wObj=new WrapperOption();
            wObj.label=obj;
            if(obj=='one_time')
            {
               wObj.label='One Time'; 
            }
            wObj.value=obj;
            objList.add(wObj);
        }
        System.debug('objList==>'+objList);
        return objList;
    }

    public static string getFormatedDates(date dt)
    {
        Date myDate = dt; // this is new renewal date.
        Datetime myDatetime = Datetime.newInstance(myDate.year(), myDate.month(), myDate.day());
        String renewalDate = myDatetime.format('EEEE, MMMM d, yyyy');
        return renewalDate;
    }

  //Created by Mohd Sahil 26 Oct 2023.
  @AuraEnabled
  public static String updateSubscriptionLineItem(ManageSubsWrapper subsLineItem)
  {
      system.debug('subsLineItem'+subsLineItem);
        if(!String.isEmpty(subsLineItem.id) && !String.isEmpty(subsLineItem.subscritptionId) && !String.isEmpty(subsLineItem.microsoftId)) 
        {
            // if(subsLineItem.status == 'Suspended' || subsLineItem.status == 'Deleted')
            // {
            //     subsLineItem.autoRenew = false;
            // }

            HttpResponse response = UpdateMicrosoftStatus.updateStatus(subsLineItem);
            System.debug('response Code==> 294=>'+response.getStatusCode());
            if(response.getStatusCode() == 200 || response.getStatusCode() == 202)
            {
                return 'Success';
            }
            else {
                system.debug('error==>'+response.getBody());
                String jsonStr = response.getBody();
                Map<String,Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(jsonStr);

                String description = (String)responseMap.get('description');
                return description;
            }

            // return 'Success';
        }

        return 'Error';
  }

    // public class ManageSubsWrapper
    // {
    //     @AuraEnabled
    //     public String name                  {set;get;}
    //     @AuraEnabled
    //     public String id                    {set;get;}
    //     @AuraEnabled
    //     public Boolean autoRenew            {set;get;}
    //     @AuraEnabled
    //     public String subscritptionId       {set;get;}
    //     @AuraEnabled
    //     public Decimal quantity             {set;get;}
    //     @AuraEnabled
    //     public String status                {set;get;}
    //     @AuraEnabled
    //     public String billingFrq            {set;get;}
    //     @AuraEnabled
    //     public String termDuration          {set;get;}
    //     @AuraEnabled
    //     public String category              {set;get;} 
    //     @AuraEnabled
    //     public String renewDate             {set;get;} 
    //     @AuraEnabled
    //     public String cancelDate             {set;get;} 
    //     @AuraEnabled
    //     public Boolean flag                 {set;get;} 
    //     @AuraEnabled
    //     public Boolean incQtyFlag            {set;get;} 
    // }

    public class WrapperOption
    {
        @AuraEnabled public string label;
        @AuraEnabled public string value;
    }
}