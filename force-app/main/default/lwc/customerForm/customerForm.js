import { LightningElement,track ,wire } from 'lwc';
// import createCustomer from '@salesforce/apex/createCustomerMS.createCustomer';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import ACCOUNT_OBJECT from '@salesforce/schema/Account';
import { getPicklistValuesByRecordType } from 'lightning/uiObjectInfoApi';
import BillingStateCode from "@salesforce/schema/Account.BillingStateCode";
import BillingCountryCode from "@salesforce/schema/Account.BillingCountryCode";
import createCustomer from '@salesforce/apex/createCustomerMS.createNewCustomer';
import modal from "@salesforce/resourceUrl/CustomerForm";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { loadStyle } from "lightning/platformResourceLoader";
import Id from "@salesforce/user/Id";

export default class CustomerForm extends LightningElement {
  @track userId = Id;
  @track isLoaded = false;
  @track isModalOpen = false;
  @track isSubmitBtnDsbl = false;
  @track recordTypeId;
  @track billingStateOptions = [];
  @track billingState = [];
  @track billingCountryOptions = [];
  @track billingCountry = [];
  contacts=[];
  isInvalid = false; // this is used for postal code.
  isAccept = false; // this is used for Agreement.
  // @track agreement;
  @track fields = {
      firstName: '',
      lastName: '',
      phoneNumber: '',
      domain: '',
      email: '',
      companyName: '',
      addressLine1: '',
      city: '', 
      state: '',
      postalCode: '',
      country: 'AU',
      agreement:'true'
  };

  //   countryOptions = [
  //     { label: 'Australia', value: 'AU' },
  //     { label: 'Papua New Guinea', value: 'PG' },
  //     { label: 'Fiji', value: 'FJ' },
  // ];


  //allPicklist;
    @wire(getPicklistValuesByRecordType, {objectApiName: ACCOUNT_OBJECT, recordTypeId: '012000000000000AAA'})
    wiredValues({ error, data }) {
        if (data) {
            //this.allPicklist = data.picklistFieldValues;

            if(data.picklistFieldValues && data.picklistFieldValues[BillingCountryCode.fieldApiName]){
              this.billingCountryOptions = JSON.parse(JSON.stringify(data.picklistFieldValues[BillingCountryCode.fieldApiName]));
              this.billingCountry = this.billingCountryOptions.values;
              console.log('billing option==>',JSON.stringify(this.billingCountry));
              console.log('Country==>',JSON.stringify(data.picklistFieldValues[BillingCountryCode.fieldApiName]));
              
            }

            if(data.picklistFieldValues && data.picklistFieldValues[BillingStateCode.fieldApiName]){
                this.billingStateOptions = JSON.parse(JSON.stringify(data.picklistFieldValues[BillingStateCode.fieldApiName]));
                console.log('Billing State==>',JSON.stringify(data.picklistFieldValues[BillingStateCode.fieldApiName]));
                let key = this.billingStateOptions.controllerValues['AU'];
                this.billingState = this.billingStateOptions.values.filter(opt => opt.validFor.includes(key)); 
            }

            this.error = undefined;
        } else {
            this.error = error;
        }
    }


  connectedCallback(){
    loadStyle(this, modal);
  }


    handleInputChange(event){
        const address = this.template.querySelector('lightning-input-address');
        //  console.log(' VALUE==>',event.detail.checked);
        this.fields[event.currentTarget.dataset.field] = event.detail.value;
       
        // console.log(' Agreement==>',event.currentTarget.dataset.field);
        if(event.currentTarget.dataset.field == 'agreement')
        {
          this.fields[event.currentTarget.dataset.field] = event.detail.checked;
          if(!event.detail.checked)
          {
            this.isAccept = true;
          }
          else{
            this.isAccept = false;
          }
        }
        if(event.currentTarget.dataset.field == 'country'){
          this.fields.state = '';
          let key = this.billingStateOptions.controllerValues[event.detail.value];
          this.billingState = this.billingStateOptions.values.filter(opt => opt.validFor.includes(key));
        }
        console.log('fields value==>',JSON.stringify(this.fields));
       
    }

    handlePostalCode(event) {
      const inputPincode = event.detail.value;
      const regexPattern = /^\d{4}$/;
      console.log('Postal code=>',inputPincode);
      if (regexPattern.test(inputPincode)) {
          this.isInvalid = false;
          this.fields[event.currentTarget.dataset.field] = inputPincode;
      } else {
          this.isInvalid = true;
      }
  }

    handleSubmit()
     {
        // Perform form submission and validation here
        // You can check if the required fields are filled in before submitting the form.
        
        const inputFields = this.template.querySelectorAll('.validate');
        console.log('domain==>',this.fields.domain);
        let isValid = true;

        inputFields.forEach((field) => {
            if (field.required && !field.value && !field.checked ) {
              field.setCustomValidity(field.messageWhenValueMissing);
              field.reportValidity();
              isValid = false;
            } else {
              field.setCustomValidity('');
              field.reportValidity();
            }
          });

      

        if (isValid && !this.isInvalid && !this.isAccept)
        {
          this.isSubmitBtnDsbl = true;
          this.isLoaded = true;
          console.log('isvalid==>')
          var contact=
          {
              FirstName: this.fields.firstName,
              LastName: this.fields.lastName,
              Email: this.fields.email,
              Phone: this.fields.phoneNumber,
              MailingStreet: this.fields.addressLine1,
              MailingCity: this.fields.city,
              MailingStateCode: this.fields.state,
              MailingCountryCode: this.fields.country,
              MailingPostalCode: this.fields.postalCode,
              IsTriggerRunning__c:true
          };
        var pass=
        {
            Name: this.fields.companyName,
            Domain: this.fields.domain ,
            BillingStreet: this.fields.addressLine1,
            BillingCity: this.fields.city,
            BillingState: this.fields.state,
            BillingPostalCode: this.fields.postalCode,
            BillingCountry: this.fields.country,
            Contact:contact
        };
          
          console.log('all field fills==>',JSON.stringify(pass));

          this.handleCreateCustomer(JSON.stringify(pass));

        }
    }

    hideModalBox() {  
        this.isModalOpen = false;

        this.fields = {
          firstName: '',
          lastName: '',
          phoneNumber: '',
          domain: '',
          email: '',
          companyName: '',
          addressLine1: '',
          city: '', 
          state: '',
          postalCode: '',
          country: 'AU',
          agreement:''
      };

    }

    handleCreateCustomer(body)
    {
      createCustomer({ wrapperText: body, parentId: this.userId})
        .then(result => {
          console.log('Result', result);
          this.isLoaded = false;
          if(result == 'Success')
          {
           // this.isSubmitBtnDsbl = true;
            this.showSuccessToast();
            this.showInfoToast();
            this.hideModalBox();
            setTimeout(()=>{
              window.location.reload();
            },8000);
          }
          else if(result == 'D')
          {
            this.isSubmitBtnDsbl = false;
            console.log('else part',JSON.stringify(result));
            let msg = 'Domain already exist in the system.';
            this.showErrorToast(msg);
          }
          else if(result == 'A')
          {
            this.isSubmitBtnDsbl = false;
            console.log('else part',JSON.stringify(result));
            let msg='Customer already exist';
            this.showErrorToast(msg);
          }
        })
        .catch(error => {
          console.error('Error:', error);
          this.isSubmitBtnDsbl = false;
          this.isLoaded = false;        
          const evt = new ShowToastEvent({
            title: 'ERROR',
            message: error.body ? error.body.pageErrors.message : error.message, //'Some error occured, please contact admin!'
            variant: 'error'
        });
        this.dispatchEvent(evt);
          
      });
   }

   showSuccessToast()
    {
      const event = new ShowToastEvent({
          title: 'Success',
          message: 'Customer create successfully.',
          variant: 'success',
          mode: 'dismissable'
      });
      this.dispatchEvent(event);
   }

   showInfoToast()
    {
      const event = new ShowToastEvent({
          title: 'Info',
          message: 'It will take some time for the Account/Contact created to reflect on Microsoft Partner Center. It will take around 5-10 minutes to the records to be reflected in Microsoft Partner Center.',
          variant: 'info',
          mode: 'sticky'
      });
      this.dispatchEvent(event);
   }

    showErrorToast(message)
    {
      const evt = new ShowToastEvent({
          title: 'Error',
          message: message,
          variant: 'error',
          mode: 'dismissable'
      });
      this.dispatchEvent(evt);
    }
    
    openModal()
    {
      this.isModalOpen = true;
    }
}