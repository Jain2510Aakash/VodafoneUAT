/*
* Created By: RK	
* Date : 26-12-2023
* Test Class Name : CustomerApprovalControllerTest.
* Last ModifiedDate : 26-12-2023
*/
public class AcceptancePdfController 
{
	private Map<Id, RecordType> requestRecordTypes;
	private Map<Id, RecordType> requestDetailRecordTypes;

	public List<Integer> orderedKeys {get; private set;}
	public Map<Integer, Section> sections {get; private set;}

	public List<String> requestDetailOrderedKeys {get; private set;}
	public Map<String, RequestDetailSection> requestDetailSections {get; private set;} //recordtype name, list of request details section

	public String title {get; private set;}
	
	public Request__c request {get; set;}
	public List<Attachment> attachments {get; set;}
	public List<ContentDocumentLink> files {get; set;}

	public Boolean errorState {get; private set;}

	public String termsAndConditionsUrl {get; private set;}
	public String vodafoneWebSiteUrl {get; private set;}

	public String customerName {get; private set;}
	public Util__c utilObject {get; set;} //used only to render fields on the page

	public Boolean showConnectTC {get; private set;}
	public Boolean showDisconnectTC {get; private set;}

	public AcceptancePdfController(){
		errorState = false;

		showConnectTC = false;
		showDisconnectTC = false;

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

		//if(String.isBlank(customerName)){
		//	errorMessage = 'Customer name was not provided';
		//	showErrorMessage = true;
		//	errorState = true;
		//	return;
		//}

		List<Request__c> requestRt = [select RecordTypeId, Status__c from Request__c where Id=:requestId and Generated_Token__c=:requestToken];
		if(requestRt==null || requestRt.isEmpty()){
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Failed to find request'));
			errorState = true;
			return;
		}

		/*if(!'Pending customer approval'.equals(requestRt.get(0).Status__c)){
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Request is not pending customer approval'));
			errorState = true;
			return;
		}*/

		//check if there is pending approval
		/*List<ProcessInstance> pi = [Select ID From ProcessInstance  Where TargetObjectID = :requestRt[0].Id AND Status = 'Pending'];
		if(pi.isEmpty()){
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'There is no pending approval for your request'));
			errorState = true;
			return;
		}*/

		requestRecordTypes = new Map<Id, RecordType>([select Id, Name, DeveloperName from RecordType where IsActive=true and SobjectType='Request__c']);
		requestDetailRecordTypes = new Map<Id, RecordType>([select Id, Name, DeveloperName from RecordType where IsActive=true and SobjectType='Request_Detail__c']);

		String recordTypeDeveloperName = requestRecordTypes.get(requestRt.get(0).RecordTypeId).DeveloperName;
		try{
			setRequestFields(recordTypeDeveloperName);
			setRequestDetailFields(recordTypeDeveloperName);
			queryRequest(requestId, requestToken);
			queryRequestDetails(requestId, requestToken,recordTypeDeveloperName);
			queryRequestAttachments(requestId, requestToken);
			utilObject = new Util__c();

			termsAndConditionsUrl = CustomSetting.getStringValue(CustomSetting.CustomSettingType.System_Settings, 'termsAndConditions.URL');
			vodafoneWebSiteUrl = CustomSetting.getStringValue(CustomSetting.CustomSettingType.System_Settings, 'vodafoneWebsite.URL');
		}catch(CustomException ce){
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,ce.getMessage()));
			errorState = true;
			return;
		}
	}

	private void setRequestFields(String recordTypeDeveloperName){
		//get all the field sets for the request object and then pick the ones that match record type name
		Map<String, Schema.FieldSet> requestFieldsetMap = Schema.SObjectType.Request__c.fieldSets.getMap();
		System.debug('found field sets = '+requestFieldsetMap.size());
		sections = new Map<Integer, Section>();
		for(String fieldsetName:requestFieldsetMap.keySet()){
			String fieldsetName_lower = fieldsetName.toLowerCase();
			String recordTypeDeveloperName_lower = recordTypeDeveloperName.toLowerCase();

			if(!fieldsetName_lower.equals(recordTypeDeveloperName_lower) && fieldsetName_lower.startsWith(recordTypeDeveloperName_lower)){
				Section section = new Section();
				section.title = requestFieldsetMap.get(fieldsetName).getLabel();
				section.apiName = requestFieldsetMap.get(fieldsetName).getName();
				section.fields = requestFieldsetMap.get(fieldsetName).getFields();

				String orderStr = fieldsetName_lower.substringAfter(recordTypeDeveloperName_lower+'_');
				System.debug('orderStr = '+orderStr);

				if(orderStr.isNumeric()){
					Integer order = Integer.valueOf(orderStr);
					sections.put(order, section);
				}
			}
		}
		if(sections.isEmpty()){
			throw new CustomException('Request field sets do not exist that match '+recordTypeDeveloperName+' record type');
		}

		System.debug('sections = '+sections.size());
		orderedKeys = new List<Integer>();
		orderedKeys.addAll(sections.keySet());
		orderedKeys.sort();
	}

	private void setRequestDetailFields(String recordTypeDeveloperName){
		//get all the field sets for the request detail object and then pick the ones that match record type name
		Map<String, Schema.FieldSet> requestDetailFieldsetMap = Schema.SObjectType.Request_Detail__c.fieldSets.getMap();
		System.debug('found request detail field sets = '+requestDetailFieldsetMap.size());
		requestDetailSections = new Map<String, RequestDetailSection>();
        //integer count = 1;
		for(String fieldsetName:requestDetailFieldsetMap.keySet()){
			//for(RecordType requestDetailRecordType:requestDetailRecordTypes.values()){
				String fieldsetName_lower = fieldsetName.toLowerCase();
				String recordTypeDeveloperName_lower = recordTypeDeveloperName.toLowerCase();
				System.debug('setRequestDetailFields{() fieldsetName_lower = '+fieldsetName_lower);
				System.debug('setRequestDetailFields{() recordTypeDeveloperName_lower = '+recordTypeDeveloperName_lower);
				if(fieldsetName_lower.equals(recordTypeDeveloperName_lower)){
					RequestDetailSection requestDetailSection = new RequestDetailSection();
					requestDetailSection.title = requestDetailFieldsetMap.get(fieldsetName).getLabel();
					requestDetailSection.apiName = requestDetailFieldsetMap.get(fieldsetName).getName();
					requestDetailSection.fields = requestDetailFieldsetMap.get(fieldsetName).getFields();
					requestDetailSection.requestDetails = new List<Request_Detail__c>();
					
					requestDetailSections.put(recordTypeDeveloperName_lower, requestDetailSection);
				}
            
                if(!fieldsetName_lower.equals(recordTypeDeveloperName_lower) && fieldsetName_lower.startsWith(recordTypeDeveloperName_lower) && recordTypeDeveloperName_lower!='new_connection')
                {
                    
                    RequestDetailSection requestDetailSection = new RequestDetailSection();
					requestDetailSection.title = requestDetailFieldsetMap.get(fieldsetName).getLabel();
					requestDetailSection.apiName = requestDetailFieldsetMap.get(fieldsetName).getName();
					requestDetailSection.fields = requestDetailFieldsetMap.get(fieldsetName).getFields();
					requestDetailSection.requestDetails = new List<Request_Detail__c>();
                    
                    String keyICTService = requestDetailFieldsetMap.get(fieldsetName).getLabel();
                    requestDetailSections.put(keyICTService, requestDetailSection);					
					//requestDetailSections.put(recordTypeDeveloperName_lower+count, requestDetailSection);
                    //count++;
                }
			//}
		}
	}

	private void queryRequest(String requestId, String requestToken){
		Set<String> queryFields = new Set<String>{'Id', 'BAN__c', 'RecordTypeId', 'Agree_With_Terms_And_Conditions__c', 'Generated_Token__c'};
		
		Boolean findAnyMSISDN = false;

		for(Section section:sections.values()){
			for(Schema.FieldSetMember field:section.fields){
				if('Any_MSISDN__c'.equalsIgnoreCase(field.getFieldPath())){
					findAnyMSISDN = true;
				}
				queryFields.add(field.getFieldPath());
			}
		}

		String query = 'select ';
		for(String fieldName:queryFields){
			query += fieldName+', ';
		}
		query = query.removeEnd(', ');
		query += ' from Request__c where Id=:requestId and Generated_Token__c=:requestToken';
		System.debug('request query = '+query);

		request = Database.query(query);

		if(findAnyMSISDN && String.isNotBlank(request.BAN__c)){
			BAN__c ban = [select Id, (select Name from MSISDNs__r limit 1) from BAN__c where Id=:request.BAN__c];
			if(ban.MSISDNs__r!=null && !ban.MSISDNs__r.isEmpty()){
				request.Any_MSISDN__c = ban.MSISDNs__r[0].Name;
			}
		}

		title = requestRecordTypes.get(request.RecordTypeId).Name;
		if('Disconnection'.equalsIgnoreCase(title)){
			title = 'Disconnection Cost Summary';
			showDisconnectTC = true;
		}else{
			showConnectTC = true;
		}
	}

	private void queryRequestDetails(String requestId, String requestToken,String recordTypeDeveloperName){
		Set<String> queryFields = new Set<String>{'Id', 'RecordTypeId','Service_Type__c'};

		Set<String> requestDetailFields = new Set<String>();
		for(RequestDetailSection section:requestDetailSections.values()){
			for(Schema.FieldSetMember field:section.fields){
				queryFields.add(field.getFieldPath());
			}
		}
		
		String query = 'select ';
		for(String fieldName:queryFields){
			query += fieldName+', ';
		}
		query = query.removeEnd(', ');
		query += ' from Request_Detail__c where Request__c=:requestId and Request__r.Generated_Token__c=:requestToken';

		System.debug('Request Details query = '+query);

		List<Request_Detail__c> requestDetails = Database.query(query);

		System.debug('found requestDetails = '+requestDetails);

		if(!requestDetails.isEmpty()){
			for(Request_Detail__c requestDetail:requestDetails){
                
				//if(requestDetailRecordTypes.containsKey(requestDetail.RecordTypeId)){
					//String recordTypeDeveloperName_lower = requestDetailRecordTypes.get(requestDetail.RecordTypeId).DeveloperName.toLowerCase();
					String recordTypeDeveloperName_lower =recordTypeDeveloperName.toLowerCase();
					if(requestDetailSections.containsKey(recordTypeDeveloperName_lower)){
						RequestDetailSection requestDetailSection = requestDetailSections.get(recordTypeDeveloperName_lower);
						requestDetailSection.requestDetails.add(requestDetail);
					}
                
                 	if(requestDetailSections.containsKey('New Connection ICT ' + requestDetail.Service_Type__c)){
						RequestDetailSection requestDetailSection = requestDetailSections.get('New Connection ICT ' + requestDetail.Service_Type__c);
						requestDetailSection.requestDetails.add(requestDetail);
                       
					}
				//}
			}
		}

		//remove empty
		for(String keyStr:requestDetailSections.keySet()){
			if(requestDetailSections.get(keyStr).requestDetails.isEmpty()){
				requestDetailSections.remove(keyStr);
			}
		}
		requestDetailOrderedKeys = new List<String>();
		if(!requestDetailSections.isEmpty()){
			System.debug('requestDetailSections = '+requestDetailSections.size());
			requestDetailOrderedKeys.addAll(requestDetailSections.keySet());
			requestDetailOrderedKeys.sort();
		}
	}

	private void queryRequestAttachments(String requestId, String requestToken){
		//find attachments
		attachments = [select Name from Attachment where ParentId=:requestId];

		//find content documents
		files = [
			select 
				ContentDocument.LatestPublishedVersionId, 
				ContentDocument.Title,
				ContentDocumentId 
			from ContentDocumentLink 
			where 
				LinkedEntityId = :requestId
		];
	}

	public PageReference doAccept(){
		if(!request.Agree_With_Terms_And_Conditions__c){
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'You have not agreed to terms and conditions'));
			return null;
		}

		request.Date_Form_is_submitted__c = Date.today();
		request.Name_of_Authorized_Signatory__c = customerName;
		//update request;

		System.debug('generating pdf');
		/*PageReference pdfPage = Page.CustomerApprovalPDF;
        pdfPage.getParameters().put('id',request.Id);
        pdfPage.getParameters().put('t',request.Generated_Token__c);
        pdfPage.setRedirect(true);
	 	Attachment att = new Attachment();
	 	if(!Test.isRunningTest()){
	  		att.Body = pdfPage.getContent();
	 	}else{
	 		att.Body = Blob.valueOf('test');
	 	}
	  	att.Name = 'CustomerApproval-'+DateTime.now().format('yyyy-MM-dd-HH-mm');
	  	att.ParentId = request.Id;
	  	insert att;*/

		System.debug('starting Approval');

		if(String.isBlank(utilObject.Text_Area_Long_1__c)){
			utilObject.Text_Area_Long_1__c = 'Approved';
		}

		String comment = utilObject.Text_Area_Long_1__c;
		if(String.isNotBlank(customerName)){
			comment = customerName+': '+comment;
		}

		processApproval('Approve', request.Id, comment);
		//startApproval(request.Id);
		
		System.debug('Go to result page');
		PageReference pr = Page.CustomerApprovalResult;
		pr.getParameters().put('ttl', title);
		pr.getParameters().put('tp', 'alert alert-success');
		pr.getParameters().put('msg', 'You have accepted '+title);
		pr.setRedirect(true);
		return pr;
	}

	public PageReference doDecline(){
		System.debug('decline started');

		if(String.isBlank(utilObject.Text_Area_Long_1__c)){
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Comment was not entered. Please enter your decline reason into the comment field.'));
			return null;
		}

		String comment = utilObject.Text_Area_Long_1__c;
		if(String.isNotBlank(customerName)){
			//comment = customerName+': '+comment;
		}
		processApproval('Reject', request.Id, comment);
		
		System.debug('Go to result page');
		PageReference pr = Page.CustomerApprovalResult;
		pr.getParameters().put('ttl', title);
		pr.getParameters().put('tp', 'alert alert-success');
		pr.getParameters().put('msg', 'You have rejected '+title);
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

	public void startApproval(Id recordId){
		if(String.isBlank(recordId)){
			throw new CustomException('Failed to start approval process. Record id is not provided.');
		}

		try{
			Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
			req.setComments('Submitted for approval. Please approve.');
			req.setObjectId(recordId);

			Approval.ProcessResult result = Approval.process(req);
		}catch(Exception e){
			//no approval process to start.
		}
	}

	public class Section{
		public String title {get; set;}
		public String apiName {get; set;}
		public List<Schema.FieldSetMember> fields {get; set;}
	}

	public class RequestDetailSection{
		public String title {get; set;}
		public String apiName {get; set;}
		public List<Schema.FieldSetMember> fields {get; set;}
		public List<Request_Detail__c> requestDetails {get; set;}
	}
}