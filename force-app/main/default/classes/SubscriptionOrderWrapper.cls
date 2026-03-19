//JSON wrapper to get subscription Id and its used in CreateCartRequest
public class SubscriptionOrderWrapper{
    public Orders[] orders;
    public class Orders {
        public String id;   //da99f4727a4e
        public LineItems[] lineItems;

    }
    public class LineItems {
        public String subscriptionId;   //accc394a-5b61-43e1-cafa-9146e6aab9e3
    }
    public static SubscriptionOrderWrapper parse(String json){
        return (SubscriptionOrderWrapper) System.JSON.deserialize(json, SubscriptionOrderWrapper.class);
    }

}