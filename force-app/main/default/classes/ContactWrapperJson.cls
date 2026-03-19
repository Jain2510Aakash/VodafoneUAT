public class ContactWrapperJson {
  public cls_CompanyProfile CompanyProfile{ get; set; }
    public cls_BillingProfile billingProfile{ get; set; }

    public class cls_CompanyProfile {
        public  String Domain{ get; set; } // Vooegapigirikon26.onmicrosoft.com
    }

    public class cls_BillingProfile {
        public String email{ get; set; } // rohit.dua@informa.com
        public String culture{ get; set; } // en-AU
        public String language{ get; set; }// en
        public String companyName{ get; set; }  // Girikon
        public cls_DefaultAddress defaultAddress{ get; set; }
    }

    public class cls_DefaultAddress {
        public String country{ get; set; }  // AU
        public String region{ get; set; }  // delhi
        public String city{ get; set; }  // delhi
        public String state{ get; set; }  // delhi
        public String addressLine1{ get; set; }  // ROhini
        public String postalCode{ get; set; }  // 1234
        public String firstName{ get; set; } // rohit1
        public String lastName{ get; set; } // duaapihit
        public String phoneNumber{ get; set; }  // 8588007709
    }

    public static ContactWrapperJson parse(String json) {
        return (ContactWrapperJson) System.JSON.deserialize(json, ContactWrapperJson.class);
    }
}