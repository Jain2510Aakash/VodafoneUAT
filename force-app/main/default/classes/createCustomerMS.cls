/*
Created By          : 
Created On          : 
@description        : 
Test Class          : createCustomerMSTest (94%)

Modification log --
Modified By         : Girikon (Mohd Sahil)
Modified On         : Oct 10, 2023
@descrption         : This class is a controller class for customerForm LWC and this class used to create the Account and contact. That method name (createNewCustomer).
*/
public without sharing class createCustomerMS {

  public static String gsRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();
  public static String contactRecordTypeID = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('MS Customer').getRecordTypeId();

  // @auraenabled
  // public static string createCustomer(string body,string parentId){
  //   String endpoint ='https://api.partnercenter.microsoft.com/v1/customers';
  //             string access_token = getAccesstoken.GetaccessTokenCallout();
  //      //body ='{"CompanyProfile": {"Domain": "Vooegapigirikon26.onmicrosoft.com"},"billingProfile": {"email": "rohit.dua@informa.com","culture": "en-AU","language": "en","companyName": "Girikon","defaultAddress": {"country": "AU","region": "delhi","city": "delhi","state": "delhi","addressLine1": "ROhini","postalCode": "1234","firstName": "rohit1","lastName": "duaapihit","phoneNumber": "8588007709"}}}';
  //             system.debug('access_token' + access_token);
  //             Http http = new Http();
  //             HttpRequest request = new HttpRequest();
  //             request.setEndpoint(endpoint);
  //             request.setMethod('POST');
  //             request.setTimeout(120000);
  //             request.setHeader('Authorization','Bearer '+access_token); 
  //             request.setHeader('Content-Type', 'application/json');
  //             request.setbody(body);
  //             HttpResponse response = http.send(request);
  //             // Parse the JSON response
  //             if (response.getStatusCode() == 201) {
  //                 System.debug('The status code returned was not expected: ' +
  //                             response.getBody());
  //                 createCustomerWrapper deserializeResponse = createCustomerWrapper.parse(response.getBody());
  //                 system.debug('deserializeResponse@@ : '+deserializeResponse);
  //                 list<contact> cList = new list<Contact>();
  //                 list<account> aList = new list<account>();
  //                 Account a  = new Account();
  //                  a.BillingCity =deserializeResponse.billingProfile.defaultAddress.city;
  //                     a.BillingCountry=deserializeResponse.billingProfile.defaultAddress.country;
  //                     a.BillingState =deserializeResponse.billingProfile.defaultAddress.state;
  //                     a.BillingStreet =deserializeResponse.billingProfile.defaultAddress.region;
  //                     a.BillingPostalCode =  deserializeResponse.billingProfile.defaultAddress.postalCode;
  //                     a.Domain__c = deserializeResponse.companyProfile.domain;
  //                     a.Microsoft_ID__c = deserializeResponse.id;
  //                     a.Name =  deserializeResponse.companyProfile.companyName;
  //                     a.RecordTypeId = gsRecordTypeID;
  //                     //a.ParentId = parentId;
  //                     //a.Industry ='Mining & Petroleum';
  //                     insert a;
  //                  Contact c = new Contact();
  //                     c.FirstName = deserializeResponse.billingProfile.defaultAddress.firstName;
  //                     c.LastName = deserializeResponse.billingProfile.defaultAddress.lastName;
  //                     c.Email = deserializeResponse.billingProfile.email;
  //                     c.AccountId = a.id;
  //                     c.MailingCity =deserializeResponse.billingProfile.defaultAddress.city;
  //                     c.MailingCountry = deserializeResponse.billingProfile.defaultAddress.country;
  //                     c.MailingPostalCode =deserializeResponse.billingProfile.defaultAddress.postalCode;
  //                     c.MailingState =deserializeResponse.billingProfile.defaultAddress.state;
  //                     c.MailingStreet =  deserializeResponse.billingProfile.defaultAddress.region;
  //                     c.MobilePhone=  deserializeResponse.billingProfile.defaultAddress.phoneNumber;
  //                     c.Microsoft_ID__c = deserializeResponse.id;
  //                 insert c;
  //                 return 'success';
                      
  //                 //createCustomerWrapper deserializeResponse = createCustomerWrapper.parse(response.getBody());//,getCustomerWrapper.parse.class);
  //               } else {
  //                   errorwrapper deserializeResponse = errorwrapper.parse(response.getBody());
  //                   system.debug('deserializeResponse' + deserializeResponse.message);
  //                   //return 'error';
  //                 //System.debug(response.getBody());
  //                 return  deserializeResponse.message;
  //             }
  // }

  @auraenabled
  public static String createNewCustomer(String wrapperText, string parentId)
  {
    // System.debug('wrapper==>'+wrapperText);
    // System.debug('parent Id==>'+parentId);
     String parent;
     AccountWrapper wrapper=(AccountWrapper)JSON.deserialize(wrapperText,AccountWrapper.class);
    //  System.debug('wrapper account==>'+wrapper);

    if(wrapper != null && (parentId != Null || parentId != ''))
    { 
          
      parent = [SELECT AccountId FROM User Where Id =: parentId].AccountId;
      List<Account> checkDomain = [Select Name, Domain__c From Account Where  Domain__c =: wrapper.Domain];

      // if(!checkDomain.isEmpty())
      // {
      //   return 'D'; // D means Domain aleady exist.
      // }
      // else
      // {
        // List<Account> accList = [Select Name,(SELECT Name , Email , MobilePhone From Contacts Where Email =: wrapper.Contact.Email limit 1) 
        // From Account  Where  ParentId =: parent]; 
        
        List<Contact> conList = [Select Email, Account.ParentId From Contact Where Account.ParentId =:parent AND Email =: wrapper.Contact.Email];
                
        if(conList.isEmpty())
        {
          Account a  = new Account();
          a.ParentId = parent;
          a.BillingCity = wrapper.BillingCity;
          a.BillingCountryCode = wrapper.BillingCountry;
          a.BillingStateCode = wrapper.BillingState;
          a.BillingStreet = wrapper.BillingStreet;
          a.BillingPostalCode =  wrapper.BillingPostalCode;
          a.Domain__c = wrapper.Domain;
          a.Name = wrapper.Name;
          a.RecordTypeId = gsRecordTypeID;
          insert a;

          if(wrapper.Contact != null && a.id != null)
          {
            wrapper.Contact.AccountId = a.id;
            wrapper.Contact.RecordTypeId = contactRecordTypeID;

            insert wrapper.Contact;

            return 'Success'; // Record create successfully in the system.
          }
        }
        else
        {
          return 'A'; // A means record already exist in the system.
        }
      //}
    }  
   return 'null';  
  }

  //Wrapper class
  public class AccountWrapper
  {
      @auraenabled
      public string Name                {get;set;}
      @auraenabled
      public string Domain              {get;set;}
      @auraenabled
      public string BillingStreet       {get;set;}
      @auraenabled
      public string BillingCity         {get;set;}
      @auraenabled
      public string BillingState        {get;set;}
      @auraenabled
      public string BillingPostalCode   {get;set;}
      @auraenabled
      public string BillingCountry      {get;set;}
      @auraenabled
      public Contact Contact             {get;set;}
  }
}