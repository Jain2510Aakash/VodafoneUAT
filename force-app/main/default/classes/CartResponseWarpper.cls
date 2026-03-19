public class CartResponseWarpper {
    public String id { get; set; } // 5d428e6c-fb9a-44b1-95be-c3a33e3799ed
    public String creationTimestamp { get; set; } // 2023-10-06T09:58:08.9743342Z
    public String lastModifiedTimestamp { get; set; } // 2023-10-06T09:58:08.9743346Z
    public String expirationTimestamp { get; set; } // 2023-10-13T09:58:10.3783974Z
    public String lastModifiedUser { get; set; } // 457aeb49-0ad6-4cd0-8de1-3bec28d5419f
    public String status { get; set; } // Active
    public List<ClsLineItems> lineItems { get; set; }
    public ClsLinks links { get; set; }
    public ClsAttributes attributes { get; set; }

    public class ClsLineItems {
        public Integer id { get; set; } // 0
        public String catalogItemId { get; set; } // MS-AZR-0145P
        public Integer quantity { get; set; } // 1
        public String billingCycle { get; set; } // monthly
        public String termDuration { get; set; } // P1Y
        public ClsProvisioningContext provisioningContext { get; set; }
        public ClsError error { get; set; }
    }

    public class ClsProvisioningContext {
    }

    public class ClsError {
        public Integer errorCode { get; set; } // 400019
        public String errorDescription { get; set; } // Availability MS-AZR-0145P referenced by line item 0 was not found.
    }

    public class ClsLinks {
        public ClsSelf self { get; set; }
    }

    public class ClsSelf {
        public String uri { get; set; } // /customers/3315f414-b865-4221-8352-b4151e6edd36/carts/5d428e6c-fb9a-44b1-95be-c3a33e3799ed
        public String method { get; set; } // GET
        public List<ClsHeaders> headers { get; set; }
    }

    public class ClsHeaders {
    }

    public class ClsAttributes {
        public String objectType { get; set; } // Cart
    }

    public static CartResponseWarpper parse(String json) {
        return (CartResponseWarpper) System.JSON.deserialize(json, CartResponseWarpper.class);
    }
}