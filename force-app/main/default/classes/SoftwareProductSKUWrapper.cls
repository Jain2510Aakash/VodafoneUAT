public class SoftwareProductSKUWrapper {

    public class Links_Z {
        public Availabilities self;
    }

    public Integer totalCount;
    public List<Items> items;
    public Links_Z links;
    public Attributes attributes;

   /* public class InventoryVariables {
    }*/

    public class Attributes {
        public String objectType;
    }

    public class Links {
        public Availabilities availabilities;
        public Availabilities self;
    }

    public class Items {
        public String id;
        public String productId;
        public String title;
        public String description;
        public Integer minimumQuantity;
        public Integer maximumQuantity;
        public Boolean isTrial;
        public List<String> supportedBillingCycles;
        public List<String> purchasePrerequisites;
        //public List<InventoryVariables> inventoryVariables;
       // public List<InventoryVariables> provisioningVariables;
        public List<String> actions;
        public DynamicAttributes dynamicAttributes;
        public Links links;
    }

    public class DynamicAttributes {
        public Boolean isMicrosoftProduct;
        public String licenseType;
    }

    public class Availabilities {
        public String uri;
        public String method;
        //public List<InventoryVariables> headers;
    }

    
    public static SoftwareProductSKUWrapper parse(String json) {
        return (SoftwareProductSKUWrapper) System.JSON.deserialize(json, SoftwareProductSKUWrapper.class);
    }
}