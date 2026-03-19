public class UpdateBillingWrapper{
    public String Id {get; set;} //a58ceba5-60ac-48e4-a0bc-2a855811807a
    public String FirstName {get; set;} //FirstName
    public String LastName {get; set;} //LastName
    public String Email {get; set;} //email@sample.com
    public String Culture {get; set;} //en-US
    public String Language {get; set;} //en
    public String CompanyName {get; set;} //CompanyName
    public ClsDefaultAddress DefaultAddress {get; set;}
    public ClsLinks Links {get; set;}
    public ClsAttributes Attributes {get; set;}

    public class ClsDefaultAddress {
        public String Country {get; set;} //US
        public String Region {get; set;}
        public String City {get; set;} //Redmond
        public String State {get; set;} //WA
        public String AddressLine1 {get; set;} //One Microsoft Way
        public ClsAddressLine2 AddressLine2 {get; set;}
        public String PostalCode {get; set;} //98052
        public String FirstName {get; set;} //FirstName
        public String LastName {get; set;} //LastName
        public String PhoneNumber {get; set;} //4255555555
    }

    public class ClsRegion {
    }

    public class ClsAddressLine2 {
    }

    public class ClsLinks {
        public ClsSelf Self {get; set;}
    }

    public class ClsSelf {
        public String Uri {get; set;} ///v1/customers/<customer-tenant-id>/profiles/billing
        public String Method {get; set;} //GET
        public List<ClsHeaders> Headers {get; set;}
    }

    public class ClsHeaders {
    }

    public class ClsAttributes {
        public String Etag {get; set;} //<etag>
        public String ObjectType {get; set;} //CustomerBillingProfile
    }

    public static UpdateBillingWrapper parse(String json){
        return (UpdateBillingWrapper) System.JSON.deserialize(json, UpdateBillingWrapper.class);
    }
}