//This is the wrapper class used in MySubscriptionController.
public without sharing class ManageSubsWrapper {
    @AuraEnabled
    public String name                  {set;get;}
    @AuraEnabled
    public String id                    {set;get;}
    @AuraEnabled
    public Boolean autoRenew            {set;get;}
    @AuraEnabled
    public String subscritptionId       {set;get;}
    @AuraEnabled
    public String catalogeId            {set;get;}
    @AuraEnabled
    public String catalogeId_AU         {set;get;}
    @AuraEnabled
    public String microsoftId           {set;get;}
    @AuraEnabled
    public Decimal quantity             {set;get;}
    @AuraEnabled
    public Decimal unitPrice             {set;get;}
    @AuraEnabled
    public String status                {set;get;}
    @AuraEnabled
    public String billingFrq            {set;get;}
    @AuraEnabled
    public String termDuration          {set;get;}
    @AuraEnabled
    public String category              {set;get;} 
    @AuraEnabled
    public String renewDate             {set;get;} 
    @AuraEnabled
    public String cancelDate            {set;get;}
    @AuraEnabled
    public String customerCountry       {set;get;}
    @AuraEnabled
    public String customerParentId      {set;get;}
    @AuraEnabled
    public String minimumQuantity       {set;get;}
    @AuraEnabled
    public String scheduleNextBilling   {set;get;}
    @AuraEnabled
    public String scheduleNextTerm      {set;get;}
    @AuraEnabled
    public Date scheduleNextDate       {set;get;} 
    @AuraEnabled
    public Decimal scheduleNextQuantity  {set;get;} 
    @AuraEnabled
    public Boolean flag                 {set;get;} 
    @AuraEnabled
    public Boolean isTrail              {set;get;} 
    @AuraEnabled
    public Boolean incQtyFlag           {set;get;} 
    @AuraEnabled public List<MySubscriptionController.WrapperOption> billingOptions  {set;get;} 
    @AuraEnabled public String friendlyName {set;get;}
    
}