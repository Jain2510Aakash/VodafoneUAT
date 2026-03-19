public class OrderError {

    public class AdditionalInformation {
    }

    public class OrderErrors {
        public String orderGroupId;
        public Integer code;
        public String description;
        public Attributes attributes;
    }

    public List<OrderErrors> orderErrors;
    public List<AdditionalInformation> additionalInformation;
    public Attributes attributes;

    public class Attributes {
        public String objectType;
    }

    
    public static OrderError parse(String json) {
        return (OrderError) System.JSON.deserialize(json, OrderError.class);
    }
}