public class createCustomerMSWrapper{
	@auraenabled public cls_CompanyProfile CompanyProfile;
	@auraenabled public cls_billingProfile billingProfile;
	public class cls_CompanyProfile {
	@auraenabled	public String Domain;	//Vodafonepngapitestgirikon26.onmicrosoft.com
	  }
	public class cls_billingProfile {
	@auraenabled	public String email;	//rohit.dua@informa.com
	@auraenabled	public String culture;	//en-AU
	@auraenabled	public String language;	//en
	@auraenabled	public String companyName;	//Girikon
	@auraenabled	public cls_defaultAddress defaultAddress;
	}
	public class cls_defaultAddress {
	@auraenabled	public String country;	//AU
	@auraenabled	public String region;	//delhi
	@auraenabled	public String city;	//delhi
	@auraenabled	public String state;	//delhi
	@auraenabled	public String addressLine1;	//ROhini
	@auraenabled	public String postalCode;	//1234
	@auraenabled	public String firstName;	//rohit1
	@auraenabled	public String lastName;	//duaapihit
	@auraenabled	public String phoneNumber;	//8588007709
	}
	public static createCustomerMSWrapper parse(String json){
		return (createCustomerMSWrapper) System.JSON.deserialize(json, createCustomerMSWrapper.class);
	}

	
}