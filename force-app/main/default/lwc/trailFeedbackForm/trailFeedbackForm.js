import { LightningElement, track, api } from 'lwc';
import updateTrialRecord from '@salesforce/apex/TrialFeedbackController.updateTrialRecord';
import getPersonalDetail from '@salesforce/apex/TrialFeedbackController.getPersonalDetail';
import getTrialStatus from '@salesforce/apex/TrialFeedbackController.getTrialStatus';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import My_Resource from '@salesforce/resourceUrl/VodafoneLogo';

export default class TrailFeedbackForm extends LightningElement {
    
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
    @track isDisabled=false;
    @track vodalogo=My_Resource;

    @track fields = {
        Overall_quality_of_the_services_provided__c: '',
        any_issues_or_problems_while_using_the_s__c: '',
        Speed_and_reliability_of_the_Internet__c: '',
        ICT_ISP_services_easy_to_set_up_use__c: '',
        Rate_the_customer_service_and_support__c: '',
        ICT_ISP_services_needs_expectation__c: '',
        Recommend_the_ICT_and_ISP_services__c: '',
        Share_experience_with_the_ICT_and_ISP__c: '', 
        Please_tell_us_about_the_overall_feedbac__c: '',
        Id:null
    };
    connectedCallback()
    {
        console.log('recordId= '+this.recordId);
        this.getTrialStatus();
    }
    getTrialStatus()
    {
        this.spinner=true;
        getTrialStatus({recordId:this.recordId})
        .then(res=>{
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
    feedbackOptions = [
        { label: '--None--', value: '' },
        { label: 'Positive', value: 'Positive' },
        { label: 'Negative', value: 'Negative' },
    ];

    handleInputChange(event)
    {        
        this.fields[event.currentTarget.dataset.field] = event.detail.value;
    }

    handleSubmit() 
    {      
        if(this.validationForm())
        {
            console.log('Test validation pass');
            this.saveRecord();
        }
        else
        {
            console.log('validation error');
        }
    }

    validationForm()
    {
        console.log('Test validation');
        let flag = true;
        const allValid = [...this.template.querySelectorAll('lightning-textarea')]
        .reduce((validSoFar, element) => {
            let invVal=true;
            invVal=element.reportValidity();
            return validSoFar && invVal;
        }, true);
        flag=allValid;

        const cmb = [...this.template.querySelectorAll('lightning-combobox')]
        .reduce((validSoFar, element) => {
            let invVal=true;
            invVal=element.reportValidity();
            return validSoFar && invVal;
        }, true);

        if(flag)
        {
            flag=cmb;
        }                    
        return flag;
    }
    // Optional: Reset the form fields after submission

    ShowToast(title, message, variant) 
    {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }

   saveRecord() {
        this.isDisabled = true;
        this.fields.Id = this.recordId;
        this.spinner = true;
        console.log('json = ' + JSON.stringify(this.fields));
        updateTrialRecord({ obj: JSON.stringify(this.fields) })
            .then(result => {
                this.ShowToast('Record Save', 'Feedback Successfully Submitted', 'success');
                this.spinner = false;
                this.VodafoneSite();
            })
            .catch(error => {
                console.error('Error:', error);
                this.isDisabled = false;
                this.spinner = false;
            });
    }

    // New method to navigate to the Vodafone page
    // navigateToVodafonePage() {
    //     this[NavigationMixin.Navigate]({
    //         type: 'standard__webPage',
    //         attributes: {
    //             url: 'https://www.vodafone.com.pg/' // Replace with your actual URL
    //         }
    //     });
    // }
    VodafoneSite() { 
		window.location="https://vodafone.com.pg/"; 
	} 

}