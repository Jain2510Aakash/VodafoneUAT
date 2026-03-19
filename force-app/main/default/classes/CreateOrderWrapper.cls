public class CreateOrderWrapper {

	public class Orders {
		public String id;
		public String alternateId;
		public String referenceCustomerId;
		public String billingCycle;
		public String currencyCode;
		public String currencySymbol;
		public List<LineItems> lineItems;
		public String creationDate;
		public String status;
		public String transactionType;
		public Links_Z links;
		public Double totalPrice;
		public Headers client;
		public Attributes attributes;
	}
public class OrderErrors {
		public String orderGroupId;
		public Integer code;
		public String description;
		public Attributes attributes;
	}

	public class LineItems {
		public Integer lineItemNumber;
		public String offerId;
		public String subscriptionId;
		public String termDuration;
		public String transactionType;
		public String friendlyName;
		public Integer quantity;
		public Pricing pricing;
		public Links links;
	}

	public class Links_Z {
		public Product self;
		public Product provisioningStatus;
		public Product patchOperation;
	}

	public List<Orders> orders;
    public List<OrderErrors> orderErrors;
	public List<Headers> additionalInformation;
	public Attributes attributes;

	public class Headers {
	}

	public class Pricing {
		public Double listPrice;
		public Double discountedPrice;
		public Double proratedPrice;
		public Double price;
		public Double extendedPrice;
	}

	public class Attributes {
		public String objectType;
	}

	public class Product {
		public String uri;
		public String method;
		public List<Headers> headers;
	}

	public class Links {
		public Product product;
		public Product sku;
		public Product availability;
	}

	
	public static CreateOrderWrapper parse(String json) {
		return (CreateOrderWrapper) System.JSON.deserialize(json, CreateOrderWrapper.class);
	}
}