public class SubscriptionTriggerHandler {
    public static String onAfterInsert(List<Subscription__c> subList){
        SubscriptionWrapper subWrap= new SubscriptionWrapper();
        List<SubscriptionWrapper.LineItemWrapper> lineItems = new List<SubscriptionWrapper.LineItemWrapper>();
        Integer counter = 0;
        for(Subscription__c sub:subList){
            if(sub.Category__c == 'Service'){
                    SubscriptionWrapper.LineItemWrapper item = new SubscriptionWrapper.LineItemWrapper();
                    item.id = counter;
                    item.catalogItemId = sub.CatalogItemId__c;	// 'MS-AZR-0145P';
                    item.quantity = sub.Quantity__c ;
                    item.billingCycle = sub.Billing_Frequency__c;
                    item.termDuration = sub.Term_Duration__c;
                    lineItems.add(item);
                    counter++;
            }else if(sub.Category__c == 'software'){
                    SubscriptionWrapper.LineItemWrapper item = new SubscriptionWrapper.LineItemWrapper();
                    item.id = counter;
                    item.catalogItemId =sub.CatalogItemId__c;// 'MS-AZR-0145P';
                    item.quantity = sub.Quantity__c ;
                    item.billingCycle = sub.Billing_Frequency__c;
                    //item.termDuration = sub.Term_Duration__c;
                    lineItems.add(item);
                    counter++;
            }
        }
        subWrap.lineItems= lineItems;
        String jsonResponse = System.JSON.serialize(subWrap);
        //createcart();
        system.debug('jsonResponse'+jsonResponse);
        return jsonResponse;
    }    
  /*  @future(Callout=true)
    public static void createcart(){
        CreateCartRequest.createCart();
    }*/
}