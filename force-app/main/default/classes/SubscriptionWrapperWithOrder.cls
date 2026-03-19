public class SubscriptionWrapperWithOrder {
public String id;
	public String offerId;
	public String offerName;
	public String friendlyName;
	public ProductType productType;
	public Integer quantity;
	public String unitType;
	public Boolean hasPurchasableAddons;
	public String creationDate;
	public String effectiveStartDate;
	public String commitmentEndDate;
	public String commitmentEndDateTime;
	public String cancellationAllowedUntilDate;
	public String billingCycleEndDate;
	public String billingCycleEndDateTime;
	public String status;
	public Boolean autoRenewEnabled;
	public ScheduledNextTermInstructions scheduledNextTermInstructions;
	public Boolean isTrial;
	public String billingType;
	public String billingCycle;
	public String termDuration;
	public String renewalTermDuration;
	public List<RefundOptions> refundOptions;
	public Boolean isMicrosoftProduct;
	public String partnerId;
	public Boolean attentionNeeded;
	public Boolean actionTaken;
	public String contractType;
	public Links links;
	public String publisherName;
	public RefundableQuantity refundableQuantity;
	public String orderId;
	public Attributes attributes;

	public class Headers {
	}

	public class RefundableQuantity {
		public Integer totalQuantity;
		public List<Headers> details;
	}

	public class ProductType {
		public String id;
		public String displayName;
	}

	public class Attributes {
		public String objectType;
	}

	public class Product {
		public String productId;
		public String skuId;
		public String availabilityId;
		public String billingCycle;
		public String termDuration;
	}

	public class Links {
		public Product_Z product;
		public Product_Z sku;
		public Product_Z availability;
		public Product_Z self;
	}

	public class Product_Z {
		public String uri;
		public String method;
		public List<Headers> headers;
	}

	public class ScheduledNextTermInstructions {
		public Product product;
		public Integer quantity;
		public String customTermEndDate;
	}

	public class RefundOptions {
		public String type;
		public String expiresAt;
	}
	public static SubscriptionWrapperWithOrder parse(String json) {
		return (SubscriptionWrapperWithOrder) System.JSON.deserialize(json, SubscriptionWrapperWithOrder.class);
	}
}