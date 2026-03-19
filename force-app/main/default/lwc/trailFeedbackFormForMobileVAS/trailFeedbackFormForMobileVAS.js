import { LightningElement,track,api,wire } from 'lwc';
import updateTrialRecord from '@salesforce/apex/TrialFeedbackController.updateTrialRecord';
import getPersonalDetail from '@salesforce/apex/TrialFeedbackController.getPersonalDetail';
import getTrialStatus from '@salesforce/apex/TrialFeedbackController.getTrialStatus';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import My_Resource from '@salesforce/resourceUrl/VodafoneLogo';
//import { getPicklistValues } from 'lightning/uiObjectInfoApi';
//import TRIAL_OBJECT from '@salesforce/schema/Trial__c';
export default class TrailFeedbackFormForMobileVAS extends LightningElement {

    @api recordId;
    @track name;
    @track role;
    @track email;
    @track phonNumber;
    @track cmpName;
    @track city;
    @track state;
    @track country;
    @track spinner=false;
    @track handlerONCFlag = false;
    @track handlerINCFlag = false;
    @track handlerVQFlag = false;
    @track handlerBEFlag = false;
    @track handlerDSEFlag = false;
    @track handlerONCValue;
    @track handlerINCValue;
    @track handlerVQValue;
    @track handlerBEValue;
    @track handlerDSEValue;
    @track handlerRatingFlag = false;
    @track handlerRatingValue;
    @track errorRating = false;
    @track errorRate = false;
    @track handlerLikeServiceValaue;
    @track handlerRecommendationChangeValue;
    @track vodalogo=My_Resource;
    @track isDisabled=false;

    @track fields = {
        Please_enter_test_mobile_or_data_number__c: '',
        Area_s_poor_network_coverage__c: '',
        Average_internet_speeds_you_received__c: '',
        How_you_to_use_our_service_again__c: '',
        recommend_us_to_a_friend_or_familymember__c: '',
        Rate_overall_network_experience_Sim__c: '',
        Share_additional_comments_or_Feedback__c: '',
        Rate_Outdoor_Network_Coverage__c: '',
        Rate_Indoor_Network_Coverage__c: '',
        Rate_Voice_Quality__c: '',
        Rate_Browsing_Experience__c: '',
        Rate_Data_Streaming_Experience__c: '',
        Please_tell_us_about_the_overall_feedbac__c: '',
        Id:null
    };
    @track selectedSpeeds = [];

    // //@wire(getPicklistValues, {
    //     recordTypeId: '012BI0000008RCjYAM', // Optional, specify the record type ID if needed
    //     fieldApiName: TRIAL_OBJECT.Average_internet_speeds_you_received__c
    // })

    feedbackOptions = [
        { label: '--None--', value: '--None--' },
        { label: 'Positive', value: 'Positive' },
        { label: 'Negative', value: 'Negative' },
    ];

    get recommend() {return [
        { label: 'Yes', value: 'Yes' },
        { label: 'No', value: 'No' },
        { label: 'Maybe', value: 'Maybe' },
    ]};

    handleChangeCheckBox(event) {
        this.selectedValue = event.detail.value;
    }
    
    get speedOptions() {
    return [
        { label: 'No coverage', value: 'No coverage' },
        { label: 'Less than 1 Mbps', value: 'Less than 1 Mbps' },
        { label: '1 to 5 Mbps', value: '1 to 5 Mbps' },
        { label: '6 to 10 Mbps', value: '6 to 10 Mbps' },
        { label: '10 to 15 Mbps', value: '10 to 15 Mbps' },
        { label: '15 to 20 Mbps', value: '15 to 20 Mbps' },
        { label: 'Above 20 Mbps', value: 'Above 20 Mbps' },
    ]};

    get selectedValues() {
        return this.selectedSpeeds.join(',');
    }

    handleChangeCheckBox(event) {
        this.selectedSpeeds = event.detail.value;
        this.fields['Average_internet_speeds_you_received__c'] = this.selectedSpeeds;

    }

    get options() {
        return [
            { label: 'Ross', value: 'option1' },
            { label: 'Rachel', value: 'option2' },
        ];
    }

    get serviceAgain() { 
        return[
        { label: 'Very likely', value: 'Very likely' },
        { label: 'Somewhat likely', value: 'Somewhat likely' },
        { label: 'Neither likely nor unlikely', value: 'Neither likely nor unlikely' },
        { label: 'Somewhat unlikely', value: 'Somewhat unlikely' },
        { label: 'Very unlikely', value: 'Very unlikely' },
    ];
    }

    connectedCallback()
    {
        this.getTrialStatus();
    }

    getTrialStatus()
    {
        this.spinner=true;
        getTrialStatus({recordId:this.recordId})
        .then(res=>{
            console.log('Test= '+res);
            this.isDisabled=res;
            this.getPersonalDtl();
        })
        .catch(error=>{
            console.log('status error= '+JSON.stringify(error));
            this.spinner=false;
        })
    }
    getPersonalDtl()
    {
        getPersonalDetail({recordId:this.recordId})
        .then(res=>{
            this.name=res.Contact__r.FirstName+' '+res.Contact__r.LastName;
            this.email=res.Contact__r.Email;
            this.phonNumber=res.Contact__r.Phone;
            this.cmpName=res.Account.Name;
            this.city=res.Account.BillingStreet+' '+res.Account.BillingCity+' '+res.Account.BillingPostalCode;
            this.state=res.Account.BillingState;
            this.country=res.Account.BillingCountry;
            this.spinner=false;
        })
        .catch(error=>{
            this.spinner=false;
            console.log('personal dtl error= '+JSON.stringify(error));
        })
    }

    handleSpeedSelection(event) {
        const selectedValue = event.target.value;
        if (event.target.checked) {
            this.selectedSpeeds = [this.selectedSpeeds, selectedValue];
        } else {
            this.selectedSpeeds = this.selectedSpeeds.filter(value => value !== selectedValue);
        }
    }

    handleSubmit() 
    {      
        if(this.validationForm())
        {
            if(this.handlerONCFlag && this.handlerINCFlag && this.handlerVQFlag && this.handlerBEFlag && this.handlerDSEFlag)
            {
                this.errorRate = false;
                if(this.handlerRatingFlag){
                    this.errorRating = false;
                    console.log('Test validation pass');
                    //this.fields['Average_internet_speeds_you_received__c'] = this.selectedSpeeds.join(';');
                    this.fields['Rate_Outdoor_Network_Coverage__c'] =this.handlerONCValue;
                    this.fields['Rate_Indoor_Network_Coverage__c'] =this.handlerINCValue;
                    this.fields['Rate_Voice_Quality__c'] =this.handlerVQValue;
                    this.fields['Rate_Browsing_Experience__c'] =this.handlerBEValue;
                    this.fields['Rate_Data_Streaming_Experience__c'] =this.handlerDSEValue;
                    this.fields['Rate_overall_network_experience_Sim__c'] =this.handlerRatingValue;

                    console.log('field data : '+JSON.stringify(this.fields));
                    this.saveRecord();
                }
                else{
                    this.errorRating = true;
                }
            }
            else{
                this.errorRate = true;
            }
        }
        else
        {
            console.log('validation error');
        }
    }

    validationForm()
    {
        console.log('Test validation');
        let isValid = true;
        let inputFields = this.template.querySelectorAll('.validate');
        inputFields.forEach(inputField => {
            if(!inputField.checkValidity()) {
                inputField.reportValidity();
                isValid = false;
            }
        });
        return isValid;
    }

    handleInputChange(event)
    {        
        this.fields[event.currentTarget.dataset.field] = event.detail.value;
    }

    handlerChangeONC(event){
        this.handlerONCFlag = event.target.checked;
        this.handlerONCValue =  event.target.value;
    }

    handlerChangeINC(event){
        this.handlerINCFlag = event.target.checked;
        this.handlerINCValue =  event.target.value;
    }

    handlerChangeVQ(event){
        this.handlerVQFlag = event.target.checked;
        this.handlerVQValue =  event.target.value;
    }

    handlerChangeBE(event){
        this.handlerBEFlag = event.target.checked;
        this.handlerBEValue =  event.target.value;
    }


    handlerChangeDSE(event){
        this.handlerDSEFlag = event.target.checked;
        this.handlerDSEValue =  event.target.value;
    }

    handlerChangeRating(event){
        this.handlerRatingFlag = event.target.checked;
        this.handlerRatingValue =  event.target.value;
    }

    saveRecord()
    {
        this.isDisabled=true;
        this.spinner=true;
        this.fields.Id=this.recordId;
        //console.log('json = '+JSON.stringify(this.fields));
        updateTrialRecord({ obj: JSON.stringify(this.fields) })
        .then(result => {
           this.ShowToast('Record Save','Feedback Successfully Save','success');
           this.spinner=false;
            this.VodafoneSite();
        })
        .catch(error => {
            console.error('Error:', error);
            this.isDisabled=false;
            this.spinner=false;
        });
    }

    ShowToast(title, message, variant) 
    {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }
    VodafoneSite() { 
		window.location="https://vodafone.com.pg/"; 
	}
    
}