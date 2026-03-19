/******************************************************************
 * Class Name:- MS_Constants
 * Description:- This class contains constants
 * Developer:- Rohit Dua
 *****************************************************************/
public class MS_Constants{
    public static String MS_NAMEDCREDENTIAL = 'callout:Access_Token';
    public static String METHOD_POST = 'POST';
    public static String METHOD_GET = 'GET';
    public static String CONTENTTYPE = 'Content-Type';
    public static String CONTENTTYPE_VALUE = 'application/x-www-form-urlencoded';
    public static String CONTENTTYPE_JSON = 'application/json';
    //class getAccesstoken -- setbody label
    public static String ACCESSTKNBODY = 'grant_type=client_credentials'+'&resource='+'https://api.partnercenter.microsoft.com';
    public static String STR_ACCESSTOKEN = 'access_token';
    public static String REDIRECT_URI = Label.MS_RedirectURL;
    public static String GRANT_TYPE = '&grant_type=';
    public static String AUTH_CODE = 'authorization_code';
    public static String ENDPOINTURL_CUST= 'https://api.partnercenter.microsoft.com/v1/customers';
    public static String TENANTID = Label.MS_TENTATNID; //'7e50d1da-6c9b-446c-ac8d-2a86d239c213';
    public static String PROUCT_ONLINESERVICES = '/products?targetView=OnlineServices';
    public static String FAMILY_ONLINESERVICE = 'OnlineService';
    public static String FAMILY_SOFTWARE = 'software';



}