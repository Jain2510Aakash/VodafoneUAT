public class getCustomerWrapper{
    public Integer totalCount;  //2
    public cls_items[] items;
    public cls_links links;
    public cls_attributes attributes;
     public class cls_items {
        public String id;   //b87f40c9-384e-4670-8933-67c486436ad6
        public cls_companyProfile companyProfile;
        public String relationshipToPartner;    //reseller
        public cls_links links;
        public cls_attributes attributes;
    }
    public class cls_companyProfile {
        public String tenantId; //b87f40c9-384e-4670-8933-67c486436ad6
        public String domain;   //rohitdua.onmicrosoft.com
        public String companyName;  //Girikon
        public cls_links links;
        public cls_attributes attributes;
    }
    class cls_links {
        public cls_self self;
    }
    class cls_self {
        public String uri;  ///customers
        public String method;   //GET
        public cls_headers[] headers;
    }
    class cls_headers {
    }
    class cls_attributes {
        public String objectType;   //Collection
    }
    public static getCustomerWrapper parse(String json){
        return (getCustomerWrapper) System.JSON.deserialize(json, getCustomerWrapper.class);
    }

    
}