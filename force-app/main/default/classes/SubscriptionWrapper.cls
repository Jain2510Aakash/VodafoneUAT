public class SubscriptionWrapper {
    public List<LineItemWrapper> lineItems { get; set; }

    public class LineItemWrapper {
        public Integer id { get; set; }
        public String catalogItemId { get; set; }
        public Decimal quantity { get; set; }
        public String billingCycle { get; set; }
        public String termDuration { get; set; }
         public string customTermEndDate{get;set;}
    }

    public static SubscriptionWrapper parse(String json) {
        return (SubscriptionWrapper) System.JSON.deserialize(json, SubscriptionWrapper.class);
    }
}