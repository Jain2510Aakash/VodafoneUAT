public class AggrementWrapperJson {
    public cls_primaryContact primaryContact{ get; set; }
    public string templateId {get;set;}
    public string dateAgreed {get;set;}
    public  string type {get;set;}
    public class cls_primaryContact {
        public String email{ get; set; }  // 1234
        public String firstName{ get; set; } // rohit1
        public String lastName{ get; set; } // duaapihit
        public String phoneNumber{ get; set; }  // 8588007709
    }

    public static AggrementWrapperJson parse(String json) {
        return (AggrementWrapperJson) System.JSON.deserialize(json, AggrementWrapperJson.class);
    }

}