public class createCustomerWrapper {
	public String id;	//8dc30d00-6320-4274-a784-95eb23bef4ca
	public String commerceId;	//861fd0bf-145a-41c2-ab66-29ddbaefccb7
	public cls_companyProfile companyProfile;
	public cls_billingProfile billingProfile;
	public String relationshipToPartner;	//reseller
	public cls_tags[] tags;
	public cls_links links;
    public cls_userCredentials userCredentials;
	public cls_attributes attributes;
	 public class cls_companyProfile {
		public String tenantId;	//8dc30d00-6320-4274-a784-95eb23bef4ca
		public String domain;	//Vodafonepngapitestgirikon.onmicrosoft.com
		public String companyName;	//Girikon
		public cls_links links;
		public cls_attributes attributes;
	}
	class cls_links {
		public cls_self self;
	}
	class cls_self {
		public String uri;	///customers/8dc30d00-6320-4274-a784-95eb23bef4ca
		public String method;	//GET
		public cls_headers[] headers;
	}
	class cls_headers {
	}
	class cls_attributes {
		public String objectType;	//Customer
	}
	public class cls_billingProfile {
		public String id;	//PWJ4-DK73-BG7-AJ4D-SGB
		public String email;	//rohit.dua@informa.com
		public String culture;	//en-AU
		public String language;	//en
		public String companyName;	//Girikon
		public cls_defaultAddress defaultAddress;
		public cls_links links;
		public cls_attributes attributes;
	}
	public class cls_defaultAddress {
		public String country;	//AU
		public String region;	//delhi
		public String city;	//delhi
		public String state;	//delhi
		public String addressLine1;	//ROhini
		public String postalCode;	//1234
		public String firstName;	//rohit1
		public String lastName;	//duaapihit
		public String phoneNumber;	//8588007709
	}
	class cls_tags {
	}
    public class cls_userCredentials {
		public String userName;	//admin
		public String password;	//oStvhqTJ1?
	}
	public static createCustomerWrapper parse(String json){
		return (createCustomerWrapper) System.JSON.deserialize(json, createCustomerWrapper.class);
	}

}