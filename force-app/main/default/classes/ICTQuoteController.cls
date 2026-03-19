/*

This class is used for Send Quote to customer 
This class is used in Visualforce Page 'ICT_Quote' and LWC Component 'quoteApprovalRequest'
Class Written By Prashant Sharma On 15-09-2023
Test Class :ICTQuoteControllerTest

*/
public without sharing class ICTQuoteController 
{
    //Test
    public String currentRecordId{get;set;}
	public Decimal totalAmountMRC{get;set;}
	public Decimal totalAmountOTC{get;set;}
	public String quoteValidDate{get;set;}
	public Decimal totalMRCGST{get;set;}
	public Decimal totalOTCGST{get;set;}
	public Decimal totalAmountOTCAndGST{get;set;}
	public Decimal totalAmountMRCAndGST{get;set;}
	
	
    public  list<QuoteLineItem> qLineItemList{get;set;}
	public ICTQuoteController(ApexPages.StandardController controller) 
    {
		
		Date todayDate= System.today();

	    String quoteGSTPercentage = System.Label.Quote_GST_Percentage;
		String quoteGSTTrailDays = System.Label.Quote_Trial_Days;
        
        Date todayDateAfreDays= todayDate.addDays(Integer.ValueOf(quoteGSTTrailDays));
        
        currentRecordId = ApexPages.CurrentPage().getparameters().get('id');        
        qLineItemList=[SELECT Id,Quote.ExpirationDate,LineNumber,Quote.RecordType.Name, QuoteId, Quantity, UnitPrice,Unit_Price__c, Total_Gst__c, Discount, Description, Product2Id, product2.name, ListPrice, Subtotal, TotalPrice, SetUp_Fee__c,Product2.Price_Type__c,CreatedBy.FirstName,CreatedBy.LastName,CreatedBy.Phone,Quote.Opportunity.Description,Quote.Currency_Type__c,CreatedBy.UserRole.name,Quote.Name,Quote.Account.Name,Quote.Quote_Number__c,Quote.CreatedDate,Quote.Version_No__c,Quote.Contact.Name,Quote.Contact.Phone,Quote.Contact.MailingStreet,Quote.Contact.MailingCity,Quote.Contact.MailingState,Quote.Contact.MailingPostalCode,Quote.Contact.MailingCountry FROM QuoteLineItem where QuoteId=:currentRecordId];
        
        String dateStr = qLineItemList[0].Quote.ExpirationDate.Day() + '/' + qLineItemList[0].Quote.ExpirationDate.Month() + '/' +qLineItemList[0].Quote.ExpirationDate.year();
		
		quoteValidDate=dateStr;
		for(QuoteLineItem qLI : qLineItemList){
			
			if(qLI.Product2.Price_Type__c=='Monthly'){
				if(totalAmountMRC!=null){				
					totalAmountMRC = totalAmountMRC + ((qLI.TotalPrice > 0) ?qLI.TotalPrice : 0);
					totalMRCGST = totalMRCGST + ((qLI.Total_Gst__c > 0) ?qLI.Total_Gst__c : 0);
				}else {
					totalAmountMRC = ((qLI.TotalPrice > 0) ? qLI.TotalPrice : 0);
					totalMRCGST = ((qLI.Total_Gst__c > 0) ?qLI.Total_Gst__c : 0);										
				}
			}
			
			if(qLI.Product2.Price_Type__c=='One Time'){
				if(totalAmountOTC!=null){					
					totalAmountOTC = totalAmountOTC + ((qLI.TotalPrice > 0) ?qLI.TotalPrice : 0);
                    totalOTCGST = totalOTCGST + ((qLI.Total_Gst__c > 0) ?qLI.Total_Gst__c : 0); 				
				}else{
					totalAmountOTC = ((qLI.TotalPrice > 0 )? qLI.TotalPrice : 0);
					totalOTCGST = ((qLI.Total_Gst__c > 0) ?qLI.Total_Gst__c : 0);
				}
			}
			
		}

        if(totalMRCGST!=null){
        	 totalAmountMRCAndGST = totalAmountMRC + totalMRCGST;   
        }
        if(totalOTCGST!=null){
           	totalAmountOTCAndGST = totalAmountOTC + totalOTCGST;
        }
    }
		
	@AuraEnabled(cacheable=false)
	public static void quoteUpdateAction(Quote obj)
    {
        DataBase.update(obj);
	}

    @AuraEnabled
    public static List<wrapperData> getQuoteDetails(string recordId)
     {
        Decimal totalMAmount=0.0;
        Decimal totalOTAmount=0.0; 
        Decimal totalGSTMAmount=0.0;
        Decimal totalGSTOTAmount=0.0; 
        List<wrapperData> returnList=new List<wrapperData> ();
        /*try 
        { */       
            List<Quote> objList=[SELECT Id,Subtotal,TotalGSTAmount__c,TotalPrice,Total_Amount_GST_Inclusive__c,Term_Duration__c,RecordTypeId,Exchange_Currency__c,Currency_Type__c,ExpirationDate,RecordType.Name, Name,CreatedDate, OpportunityId, Status, Description, ContactId, Version_No__c, Quote_Reject_Reason__c, Quote_Number__c,Owner.FirstName,Owner.LastName,Owner.Phone,Owner.Email,Owner.UserRoleId,Owner.UserRole.Name,Account.Name,Opportunity.Name,Terms_and_Conditions__c,
            Notes__c,Service_Description__c,Contact.Name,Contact.Phone,Contact.MailingStreet,Contact.MailingCity,Contact.MailingState,Contact.MailingPostalCode,Contact.MailingCountry,
            (SELECT Id, Quantity,Unit_Price__c, UnitPrice, Discount, Description, Product2Id, ListPrice, Subtotal, TotalPrice, SetUp_Fee__c,Total_Gst__c, GST__c, Product2.Price_Type__c,product2.Name,product2.Description FROM QuoteLineItems ) FROM Quote WHERE Id=:recordId AND Status='Presented'];
            if(!objList.isEmpty())
            {                
                for(QuoteLineItem obj:objList[0].QuoteLineItems)
                {
                    if(obj.Product2.Price_Type__c=='Monthly')
                    {			
                        totalMAmount = totalMAmount+obj.TotalPrice;
                        totalGSTMAmount = totalGSTMAmount + obj.Total_Gst__c;
                    }                
                    else if(obj.Product2.Price_Type__c=='One Time')
                    {
                        totalOTAmount = totalOTAmount+obj.TotalPrice;
                        totalGSTOTAmount = totalGSTOTAmount + obj.Total_Gst__c;
                    }
                }
                wrapperData returnObj=new wrapperData ();
                returnObj.quoteSubTotal=(objList[0].TotalPrice).setScale(2);
                returnObj.quoteObj=objList[0];
                returnObj.totalMAmount =totalMAmount;
                returnObj.totalOTAmount=totalOTAmount; 
                returnObj.totalGSTMAmount=totalGSTMAmount;
                returnObj.totalGSTOTAmount=totalGSTOTAmount; 
                returnObj.finalMAmount=totalMAmount+totalGSTMAmount; 
                returnObj.finalOTAmount=totalOTAmount+totalGSTOTAmount;
                returnList.add(returnObj);
            }

        /*} 
        catch (Exception e) 
        {
            throw new AuraHandledException(e.getMessage()+' '+e.getLineNumber());
        }*/
        return returnList;
    }
	public class wrapperData
    {
        @AuraEnabled public Quote quoteObj{get;set;}
        @AuraEnabled public Decimal totalMAmount {get;set;}
        @AuraEnabled public Decimal totalOTAmount {get;set;}
        @AuraEnabled public Decimal totalGSTMAmount {get;set;}
        @AuraEnabled public Decimal totalGSTOTAmount {get;set;}
        @AuraEnabled public Decimal finalMAmount {get;set;}
        @AuraEnabled public Decimal finalOTAmount {get;set;}
        @AuraEnabled public Decimal quoteSubTotal {get;set;}
    }
}