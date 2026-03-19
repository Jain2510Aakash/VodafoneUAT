public class OrderWrapper {


	public class LineItems {
		public Integer lineItemNumber;
		public String offerId;
		public String subscriptionId;
		public String termDuration;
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

	public Integer totalCount;
	public List<Items> items;
	public Links_Y links;
	public Attributes attributes;

	public class Links_Y {
		public Product self;
	}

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

	public class LineItems_Z {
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

	public class Items {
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
	}

	
	public static OrderWrapper parse(String json) {
		return (OrderWrapper) System.JSON.deserialize(json, OrderWrapper.class);
	}
}