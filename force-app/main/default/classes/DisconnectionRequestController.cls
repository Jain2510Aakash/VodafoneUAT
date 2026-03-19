public class DisconnectionRequestController {

	public Boolean errorState {get; private set;}

	public Request__c request {get; set;}

	public String msisdn_1 {get; set;}
	public String msisdn_2 {get; set;}
	public String msisdn_3 {get; set;}
	public String msisdn_4 {get; set;}
	public String msisdn_5 {get; set;}
	public String msisdn_6 {get; set;}
	public String msisdn_7 {get; set;}
	public String msisdn_8 {get; set;}
	public String msisdn_9 {get; set;}
	public String msisdn_10 {get; set;}
	public String msisdn_11 {get; set;}
	public String msisdn_12 {get; set;}

	public List<PicklistWrapper> disconnectReasons {get;set;}

	private String customerName;

	public Util__c utilObject {get; set;} //used only to render fields on the page

	public DisconnectionRequestController(){
		System.debug('DisconnectionRequestController contructor start');

		errorState = false;

		String requestId = ApexPages.currentPage().getParameters().get('id');
		String requestToken = ApexPages.currentPage().getParameters().get('t');
		customerName = ApexPages.currentPage().getParameters().get('nm');

		if(String.isBlank(requestId)){
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Request Id was not provided'));
			errorState = true;
			return;
		}

		if(String.isBlank(requestToken)){
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Request token was not provided'));
			errorState = true;
			return;
		}

		List<Request__c> requests = [select 
				Id,
				Status__c,
				BAN_frm__c,
				Customer_Name__c,
				Billing_Address__c,
				Location_Address__c,
				Request_for__c,
				Date_to_be_disconnected_suspended__c,
				Reason_for_disconnection__c
			from Request__c
			where Id=:requestId and Generated_Token__c=:requestToken
		];

		if(requests==null || requests.isEmpty()){
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Failed to find request'));
			errorState = true;
			return;
		}

		if(!'Pending_customer_complete_form'.equalsIgnoreCase(requests.get(0).Status__c)){
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Request is not pending customer complete form'));
			errorState = true;
			return;
		}

		request = requests.get(0);
		initDisconnectionReasonOptions();
		utilObject = new Util__c();
	}

	private void initDisconnectionReasonOptions(){
		disconnectReasons = new List<PicklistWrapper>();
		Schema.DescribeFieldResult fieldResult = Request__c.Reason_for_disconnection__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for(Schema.PicklistEntry f : ple){
			disconnectReasons.add(new PicklistWrapper(f.getLabel(), false));
		}
	}

	public List<MSISDN__c> findMSISDNs(){
		List<String> msisdnNumbers = new List<String>();
		
		if(String.isNotBlank(msisdn_1)){
			msisdnNumbers.add(msisdn_1);
		}
		if(String.isNotBlank(msisdn_2)){
			msisdnNumbers.add(msisdn_2);
		}
		if(String.isNotBlank(msisdn_3)){
			msisdnNumbers.add(msisdn_3);
		}
		if(String.isNotBlank(msisdn_4)){
			msisdnNumbers.add(msisdn_4);
		}
		if(String.isNotBlank(msisdn_5)){
			msisdnNumbers.add(msisdn_5);
		}
		if(String.isNotBlank(msisdn_6)){
			msisdnNumbers.add(msisdn_6);
		}
		if(String.isNotBlank(msisdn_7)){
			msisdnNumbers.add(msisdn_7);
		}
		if(String.isNotBlank(msisdn_8)){
			msisdnNumbers.add(msisdn_8);
		}
		if(String.isNotBlank(msisdn_9)){
			msisdnNumbers.add(msisdn_9);
		}
		if(String.isNotBlank(msisdn_10)){
			msisdnNumbers.add(msisdn_10);
		}
		if(String.isNotBlank(msisdn_11)){
			msisdnNumbers.add(msisdn_11);
		}
		if(String.isNotBlank(msisdn_12)){
			msisdnNumbers.add(msisdn_12);
		}

		System.debug('msisdnNumbers = '+msisdnNumbers);

		if(msisdnNumbers==null || msisdnNumbers.isEmpty()){
			throw new CustomException('Please enter at least one MSISDN number');
		}

		List<MSISDN__c> msisdns = [select Id, Name from MSISDN__c where Name in :msisdnNumbers];
		Map<String, MSISDN__c> msisdnMap = new Map<String, MSISDN__c>();
		for(MSISDN__c msisdn:msisdns){
			msisdnMap.put(msisdn.Name, msisdn);
		}

		List<String> unknownNumbers = new List<String>();
		for(String num:msisdnNumbers){
			if(!msisdnMap.containsKey(num)){
				unknownNumbers.add(num);
			}
		}
		if(!unknownNumbers.isEmpty()){
			throw new CustomException('Unknown MSISDN numbers: '+String.join(unknownNumbers, ', ') );
		}

		return msisdns;
	}

	private void validate(){
		if(String.isBlank(request.Request_for__c)){
			throw new CustomException('Please select request for');
		}

		Boolean reasonSelected = false;
		for(PicklistWrapper reason:disconnectReasons){
			if(reason.isSelected){
				reasonSelected = true;
				break;
			}
		}
		if(!reasonSelected){
			throw new CustomException('Please select reason for disconnection');
		}
	}

	public PageReference submitDisconnectionRequest(){
		try{
			List<MSISDN__c> msisdns = findMSISDNs();
			validate();

			Id disconnectionDetailRtId = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByName().get('Disconnection Detail').getRecordTypeId();

			List<String> reasons = new List<String>();
			for(PicklistWrapper reason:disconnectReasons){
				if(reason.isSelected){
					reasons.add(reason.value);
				}
			}

			request.Status__c = 'Disconnection form is submitted';
			request.Reason_for_disconnection__c = String.join(reasons, ';');
			update request;

			List<Request_Detail__c> requestDetails = new List<Request_Detail__c>();
			for(MSISDN__c msisdn:msisdns){
				Request_Detail__c requestDetail = new Request_Detail__c();
				requestDetail.Request__c = request.Id;
				requestDetail.RecordTypeId = disconnectionDetailRtId;
				requestDetail.MSISDN_Lookup__c = msisdn.Id;
				requestDetails.add(requestDetail);
			}
			insert requestDetails;

			String comment = utilObject.Text_Area_Long_1__c;
			if(String.isNotBlank(customerName)){
				comment = customerName+': '+comment;
			}
			processApproval('Approve', request.Id, comment);
		}catch(Exception e){
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,e.getMessage()));
			return null;
		}

		System.debug('Go to result page');
		PageReference pr = Page.CustomerApprovalResult;
		pr.getParameters().put('ttl', 'Disconnection Request');
		pr.getParameters().put('tp', 'alert alert-success');
		pr.getParameters().put('msg', 'Disconnection Request has been submitted');
		pr.setRedirect(true);
		return pr;
	}

	private void processApproval(String processType, Id recordId, String comment){
		Approval.ProcessWorkitemRequest[] prWkItems = New Approval.ProcessWorkItemRequest[]{};
		
		ProcessInstance[] pi = [Select ID, Status, TargetObject.Name, 
			(SELECT Id, ActorId, ProcessInstanceId FROM Workitems),
			(SELECT Id, StepStatus, Comments FROM Steps) From ProcessInstance 
			Where TargetObjectID = :recordId AND Status = 'Pending'
		];

		for(ProcessInstance instance : pi){
			for(ProcessInstanceWorkItem workItem : instance.WorkItems){
				Approval.ProcessWorkitemRequest prWkItem = new Approval.ProcessWorkitemRequest();
				prWkItem.setWorkItemID(workItem.id);
				if(String.isNotBlank(customerName)){
					prWkItem.setComments(customerName+': '+comment);
				}else{
					prWkItem.setComments(comment);
				}
				prWkItem.setAction(processType);
				prWkItems.add(prWkItem);
			}
		}		  
		
		if(!prWkItems.isEmpty()){
			Approval.ProcessResult[] appResult = Approval.process(prWkItems);
		}
	}

    public class PicklistWrapper {
        public String value {get;set;}
        public Boolean isSelected {get;set;}
        
        public PicklistWrapper(String value, Boolean isSelected) {
            this.value = value;
            this.isSelected = isSelected;
        }
    }
}