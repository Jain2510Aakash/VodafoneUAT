public class CreateSubsWithorderWrap {
public class LineItems {
		public Integer lineItemNumber;
		public String offerId;
		public String subscriptionId;
		public String termDuration;
		public String customTermEndDate;
		public String transactionType;
		public String friendlyName;
		public Integer quantity;
		public Links links;
	}

	public class Links_Z {
		public Product self;
		public Product provisioningStatus;
		public Product patchOperation;
	}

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
	public Headers client;
	public Attributes attributes;

	public class Headers {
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

public static CreateSubsWithorderWrap parse(String json) {
		return (CreateSubsWithorderWrap) System.JSON.deserialize(json, CreateSubsWithorderWrap.class);
	}
}