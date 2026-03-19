public class getCustomerEtagWrap {

    public class DefaultAddress {
        public String country;
        public String region;
        public String city;
        public String state;
        public String addressLine1;
        public String postalCode;
        public String firstName;
        public String lastName;
        public String phoneNumber;
    }

    public class CompanyProfile {
        public String tenantId;
        public String domain;
        public String companyName;
        public Links links;
        public Attributes attributes;
    }

    public String id;
    public String commerceId;
    public CompanyProfile companyProfile;
    public BillingProfile billingProfile;
    public String relationshipToPartner;
    public List<Headers> tags;
    public Links links;
    public Attributes attributes;

    public class Headers {
    }

    public class Attributes_Z {
        public String etag;
        public String objectType;
    }

    public class Attributes {
        public String objectType;
    }

    public class Links {
        public Self self;
    }

    public class Self {
        public String uri;
        public String method;
        public List<Headers> headers;
    }

    public class BillingProfile {
        public String id;
        public String email;
        public String culture;
        public String language;
        public String companyName;
        public DefaultAddress defaultAddress;
        public Links links;
        public Attributes_Z attributes;
    }

    
    public static getCustomerEtagWrap parse(String json) {
        return (getCustomerEtagWrap) System.JSON.deserialize(json, getCustomerEtagWrap.class);
    }
}