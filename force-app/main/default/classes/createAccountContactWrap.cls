public class createAccountContactWrap{
	public String id;	//4ae00c63-3be1-4f18-b9fd-7978c62b484f
	public String commerceId;	//8d06967b-b69f-4037-a10b-2c42d5efcf8e
	public cls_companyProfile companyProfile;
	public cls_billingProfile billingProfile;
	public String relationshipToPartner;	//reseller
	//public cls_tags[] tags;
	public cls_links links;
	public cls_attributes attributes;
	public class cls_companyProfile {
		public String tenantId;	//4ae00c63-3be1-4f18-b9fd-7978c62b484f
		public String domain;	//mojitGiri.onmicrosoft.com
		public String companyName;	//Mohit traders Pvt ltd
		public cls_links links;
		public cls_attributes attributes;
	}
	public class cls_links {
		public cls_self self;
	}
	public class cls_self {
		public String uri;	///customers/4ae00c63-3be1-4f18-b9fd-7978c62b484f
		public String method;	//GET
		public cls_headers[] headers;
	}
	 public class cls_headers {
	}
	public class cls_attributes {
		public String objectType;	//Customer
	}
	public class cls_billingProfile {
		public String id;	//ARHK-S4J6-BG7-AJ4D-SGB
		public String email;	//mohit@gmail.com
		public String culture;	//en-AU
		public String language;	//en
		public String companyName;	//Mohit traders Pvt ltd
		public cls_defaultAddress defaultAddress;
		public cls_links links;
		public cls_attributes attributes;
	}
	public class cls_defaultAddress {
		public String country;	//AU
		public String region;	//UP
		public String city;	//Noida
		public String state;	//UP
		public String addressLine1;	//ROhini
		public String postalCode;	//1243
		public String firstName;	//Mohit
		public String lastName;	//Aggrawal
		public String phoneNumber;	//12432143125
	}
	/*public class cls_tags {
        public string rela;
	}*/
	public static createAccountContactWrap parse(String json){
		return (createAccountContactWrap) System.JSON.deserialize(json, createAccountContactWrap.class);
	}

	
}