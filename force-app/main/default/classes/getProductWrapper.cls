public class getProductWrapper{
    public Integer totalCount;  //193
    public cls_items[] items;
    public cls_links links;
    //public cls_skus sku;
    public cls_attributes attributes;
   public  class cls_items {
        public String id;   //CFQ7TTC0HL8Z
        public String title;    //10-year audit log retention
        public String description;  //To help meet more rigorous regulatory and internal compliance obligations or support longer running investigations, organizations can now add 10-year audit log retention to Advanced Audit. Once enabled, you can access the logs in the Microsoft 365 Compliance Center or through the Office 365 Management Activity API.
        public cls_productType productType;
        public boolean isMicrosoftProduct;
        public String publisherName;    //Microsoft Corporation
        public cls_links links;
    }
   public  class cls_productType {
        public String id;   //OnlineServicesNCE
        public String displayName;  //OnlineServicesNCE
    }
   public class cls_links {
        public cls_self self;
        Public  cls_skus sku;
    }
   Public class cls_skus {
        public String uri;  ///products/CFQ7TTC0HL8Z/skus?country=PG
        public String method;   //GET
        public cls_headers[] headers;
    }
    class cls_headers {
    }
   public class cls_self {
        public String uri;  ///customers/7e50d1da-6c9b-446c-ac8d-2a86d239c213/products?targetView=OnlineServices
        public String method;   //GET
        public cls_headers[] headers;
    }
   public  class cls_attributes {
        public String objectType;   //Collection
    }
    public static getProductWrapper parse(String json){
        return (getProductWrapper) System.JSON.deserialize(json, getProductWrapper.class);
    }

    
}