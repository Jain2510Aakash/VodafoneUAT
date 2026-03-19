/*
Created By          : 
Created On          : 
@description        : 
Test Class          : GetOrderBtachTest (85%)

Modification log --
Modified By         : Girikon (Sourav T)
Modified On         : March 20, 2024
@descrption         : This class is used to get the order from mpc and create subscription salesforce also create subscription line item */
public class GetOrderBtach implements Database.Batchable<sObject>,Database.AllowsCallouts,database.stateful {
    public String  gsRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
    public string access_token = getAccesstoken.GetaccessTokenCallout();
    public Map<String,Subscription__c> exOrders = new Map<String,Subscription__c>();
    public Map<String,Account> mapOfAccs = new Map<String,Account>();
    public Map<String,Map<String,Subscription_Line_Item__c>> exSubsLineItems = new Map<String,Map<String,Subscription_Line_Item__c>>();
    public List<Account>  start(Database.BatchableContext bc) {
        List<Account> accList = [SELECT ID,Microsoft_ID__c, Name, ParentId,(select id, accountId from contacts) FROM Account WHERE Microsoft_ID__c != null AND recordtypeid =: gsRecordTypeID AND InActive__c = false];
        for(Account acc : accList) {
            mapOfAccs.put(acc.Id,acc);
            //conList.addAll(acc.contacts);
        }
        for(Subscription__c order : [SELECT Id,Microsoft_ID__c, Contact__c , Account__c,Orderid__c FROM Subscription__c WHERE Microsoft_ID__c != null AND Account__c IN : mapOfAccs.KeySet()]) {
            exOrders.put(order.OrderId__c,order);
        }
        for(Subscription_Line_Item__c sLineItem : [SELECT Account__c,Contact__c,Name,Subscription__c,SubscriptionId__c,Subscription_Name_2__c,Full_Name__c,Auto_Renew__c,Is_Trail__c FROM Subscription_Line_Item__c WHERE SubscriptionId__c = null AND Subscription__r.OrderId__c IN : exOrders.KeySet()]) {
            Map<String,Subscription_Line_Item__c> sLineItems = new Map<String,Subscription_Line_Item__c>();
            if(exSubsLineItems.containsKey(sLineItem.Subscription__c)) {
                sLineItems.putAll(exSubsLineItems.get(sLineItem.Subscription__c));
            }
            String name = String.isNotEmpty(sLineItem.Full_Name__c) ? sLineItem.Full_Name__c : sLineItem.Name;
            sLineItems.put(name,sLineItem);
            System.debug('sLineItems: '+sLineItems);
            exSubsLineItems.put(sLineItem.Subscription__c,sLineItems);
        }
        return accList;
    }
    
    public void execute(Database.BatchableContext bc,List<Account> accList) {
        List<Subscription__c> newOrders2Insert = new List<Subscription__c>();
        List<Subscription_Line_Item__c> newSubs2Insert = new List<Subscription_Line_Item__c>();
        List<Contact> conList = new List<Contact>();
        List<Subscription_Line_Item__c> exSubs2Update = new List<Subscription_Line_Item__c>();
        Map<String,list<OrderWrapper.LineItems>> subsLineItems = new Map<String,list<OrderWrapper.LineItems>>();
        
        for(Account acc : accList) {
            conList.addAll(acc.contacts);
        }
        
        for(Contact con : conList) {
            String msId = mapOfAccs.get(con.accountId).Microsoft_ID__c;
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint('https://api.partnercenter.microsoft.com/v1/customers/' +msId+ '/orders');
            request.setMethod('GET');
            request.settimeout(120000);
            request.setHeader('Authorization','Bearer '+access_token); 
            request.setHeader('Content-Type', 'contentType');
            HttpResponse response = http.send(request);
            if(response.getStatusCode() == 200) {
                OrderWrapper deserializeResponse = OrderWrapper.parse(response.getBody());
                for(OrderWrapper.items order : deserializeResponse.items) {
                    if(!exOrders.containsKey(order.id)) {
                        Subscription__c newOrder = new Subscription__c(); 
                        newOrder.Account__c = con.AccountId; 
                        newOrder.Start_Date__c = date.today();
                        newOrder.Contact__c =  con.id;
                        newOrder.Orderid__c = order.Id;
                        newOrder.Microsoft_ID__c = msId;
                        newOrder.Status__c = 'Active';
                        newOrders2Insert.add(newOrder);
                    }
                    else {
                        //updating existing subsLineItens where subscriptionId was received as null.
                        for(OrderWrapper.LineItems lineItem : order.lineItems) {
                            if(!exSubsLineItems.containsKey(exOrders.get(order.id).id)) {
                                system.debug('order salesforce Id: '+exOrders.get(order.id).id);
                                continue;
                            }
                            else {
                                String name = lineItem.friendlyName;
                                system.debug('name: '+name+' order salesforce Id: '+exOrders.get(order.id).id);
                                Subscription_Line_Item__c sLineItem = new Subscription_Line_Item__c();
                                system.debug('Name matched? '+exSubsLineItems.get(exOrders.get(order.id).id).containsKey(name));
                                sLineItem.Id = exSubsLineItems.get(exOrders.get(order.id).id).containsKey(name) ? exSubsLineItems.get(exOrders.get(order.id).id).get(name).Id : null;
                                if(sLineItem.Id != null) {
                                    sLineItem.SubscriptionId__c = lineItem.subscriptionId;
                                    if(lineItem.friendlyName.length() > 80)
                                    {
                                        sLineItem.Name = lineItem.friendlyName.substring(0, 80);
                                        sLineItem.Subscription_Name_2__c = lineItem.friendlyName.substring(81, lineItem.friendlyName.length());
                                    }else{
                                        sLineItem.Name = lineItem.friendlyName;
                                    }
                                    system.debug('Subscription with subscriptionId: '+sLineItem);
                                    exSubs2Update.add(sLineItem);
                                }
                            }
                        }
                    }
                    subsLineItems.put(order.id,order.lineItems);
                }
            }
            else {
                throw new getOrderBatchException('Request Failed!! Status Code: ' +response.getStatusCode() + 
                                                 'Status: ' + response.getStatus() +
                                                 'Body: ' + response.getBody());
            }
        }
        if(!newOrders2Insert.isEmpty()) {
            //DML Statement
            INSERT newOrders2Insert;
            
            for(Subscription__c order : newOrders2Insert) {
                for(OrderWrapper.LineItems lineItem : subsLineItems.get(order.Orderid__c)) {
                    Subscription_Line_Item__c sLineItem = new Subscription_Line_Item__c();
                    sLineItem.Account__c = order.Account__c;
                    sLineItem.Contact__c = order.Contact__c;
                    sLineItem.Subscription__c= order.id;
                    sLineItem.SubscriptionId__c = lineItem.subscriptionId;
                    if(lineItem.friendlyName.length() > 80)
                    {
                        sLineItem.Name = lineItem.friendlyName.substring(0, 80);
                        sLineItem.Subscription_Name_2__c = lineItem.friendlyName.substring(81, lineItem.friendlyName.length());
                    }else{
                        sLineItem.Name = lineItem.friendlyName;
                    }
                    newSubs2Insert.add(sLineItem);
                }
            }
            
            //DML Statement
            if(!newSubs2Insert.isEmpty()) {
                INSERT newSubs2Insert;
            }
        }
        
        if(!exSubs2Update.isEmpty()) {
            UPDATE exSubs2Update;
        }
    }
    
    public void finish(Database.BatchableContext bc) {
        if(!Test.isRunningTest()) {
            GetSubscriptionBtachfromOrder getRecs = new GetSubscriptionBtachfromOrder(''+access_token);
            database.executeBatch(getRecs,1);
        }
    }
    
    public class getOrderBatchException extends Exception  {
        
    }
}