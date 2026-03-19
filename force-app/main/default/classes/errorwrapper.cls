public class errorwrapper {

    public class Parameters {
        public String err;
    }

    public Integer code;
    public String message;
    public String description;
    public String errorName;
    public Boolean isRetryable;
    public Parameters parameters;
    public String errorMessageExtended;

    
    public static errorwrapper parse(String json) {
        return (errorwrapper) System.JSON.deserialize(json, errorwrapper.class);
    }
}