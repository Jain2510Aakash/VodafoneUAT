import { LightningElement,track,api,wire } from 'lwc';
import manageSubscriptionValidation from '@salesforce/apex/MySubscriptionController.manageSubscriptionValidation';
import updateSubscriptionLineItem from '@salesforce/apex/MySubscriptionController.updateSubscriptionLineItem';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
// All picklist Values
import { getPicklistValuesByRecordType } from 'lightning/uiObjectInfoApi';
import Subscription_Line_Item from '@salesforce/schema/Subscription_Line_Item__c';
import Billing_Frequency from "@salesforce/schema/Subscription_Line_Item__c.Billing_Frequency__c";
export default class ManageSubscriptions extends LightningElement {

    @api recordId;
    @track subsDetails = [];
    @track  subsDetailsClone = [];
    @track errorMsg = false;
    @track errorNo = false;
    @track submitbtnDsbl = true;
    @track isActive = false;
    @track isCancel = false;
    @track isSuspend = false;
    @track qtyDsbl = false;
    @track spinner = false;
    @track billingOptions=[];
    @track billingValue = [];


    get termOptions()
    {
        return [
            { label: 'Monthly', value: 'P1M' },
            { label: 'Yearly', value: 'P1Y' },
            { label: 'Triennial', value: 'P3Y' },
            { label: 'One Time', value: 'One Time' },
        ];
    }

    // get billingOptions() {
    //     return [
    //         // { label: '--None--', value: '--None--' },
    //         { label: 'Monthly', value: 'Monthly' },
    //         { label: 'Annual', value: 'Annual' },
    //         { label: 'Triennial', value: 'Triennial' },
    //     ];
    // }

    connectedCallback()
    {
        console.log('Subs Id==>',this.recordId);
        this.handleApexMethod();
    }

    //allPicklist;
    @wire(getPicklistValuesByRecordType, {
        objectApiName: Subscription_Line_Item,
        recordTypeId: '012000000000000AAA'
    })
    wiredValues({ error, data }) {
        if (data) {
           // this.allPicklist = data.picklistFieldValues;
            if(data.picklistFieldValues && data.picklistFieldValues[Billing_Frequency.fieldApiName]){
                this.billingOptions = JSON.parse(JSON.stringify(data.picklistFieldValues[Billing_Frequency.fieldApiName]));
            }
            
            console.log('OUTPUT : ',JSON.parse(JSON.stringify(data.picklistFieldValues)));
            this.error = undefined;
        } else {
            this.error = error;
        }
    }

    handleApexMethod()
    {
        this.spinner = true;
        manageSubscriptionValidation({ subsLineItemId: this.recordId })
          .then(result => {
            console.log('Result', result);
            this.spinner = false;
            this.subsDetails = result;
            if(this.subsDetails.status === 'Active')
            {
                this.isActive = true;
                this.isCancel = false;
                this.isSuspend = false;
                this.qtyDsbl = false;
            }
            else if(this.subsDetails.status === 'Suspended')
            {
                this.isActive = false;
                this.isCancel = false;
                this.isSuspend = true;
                this.qtyDsbl = true;
            }
            else if(this.subsDetails.status === 'Deleted')
            {
                this.isActive = false;
                this.isCancel = true;
                this.isSuspend = false;
                this.qtyDsbl = true;
                this.subsDetails.flag = true;
            }
            if(this.subsDetails.isTrail)
            {
                this.qtyDsbl = true;
                this.subsDetails.flag = true;
            }

            if(this.subsDetails.category && this.subsDetails.category ==='Software')
            {
                this.subsDetails.isSoftware = true;
            }
            else{
                this.subsDetails.isSoftware = false;
            }

            let key = this.billingOptions.controllerValues[this.subsDetails.termDuration];
            this.billingValue = this.billingOptions.values.filter(opt => opt.validFor.includes(key)); 

            this.subsDetailsClone = {...this.subsDetails}
            console.log('Result==>', this.subsDetails);
          })
          .catch(error => {
            this.spinner = false;
            console.error('Error:', error);
        });
    }

    hideModalBox() {  
        const closeModal = new CustomEvent("managemodal", {
            detail : false
          });
          this.dispatchEvent(closeModal);
    }

    handleInputs(event)
    {
        this.submitbtnDsbl = false;
        console.log('before subsDetails value==>',JSON.stringify(this.subsDetails));
        const name = event.currentTarget.dataset.field;
        console.log('name==>',name,'value==>',event.target.value);
        //this.subsDetails[event.currentTarget.dataset.field] = event.target.value;
       // console.log('after fields value==>',JSON.stringify(this.subsDetails));
        // if(event.currentTarget.dataset.field == 'status')
        // {
        //     console.log('under if');
        //    this.subsDetails[event.currentTarget.dataset.field] = event.target.value;
        // }
         if(event.currentTarget.dataset.field == 'autoRenew')
        {
          this.subsDetails[event.currentTarget.dataset.field] = event.target.checked;
        }
        else if(event.currentTarget.dataset.field == 'termDuration')
        {
            //console.log('term duration==>',event.target.value);
            if(event.target.value =='P1M')
            {
                this.subsDetails['billingFrq'] = 'Monthly';

            }
            else if(event.target.value =='P1Y')
            {
                this.subsDetails['billingFrq'] = 'Annual';
            }
            else if(event.target.value =='P3Y')
            {
                this.subsDetails['billingFrq'] = 'Triennial';
            }
            
                let key = this.billingOptions.controllerValues[event.target.value];
                this.billingValue = this.billingOptions.values.filter(opt => opt.validFor.includes(key));
                this.subsDetails[event.currentTarget.dataset.field] = event.target.value;
            
        }
        else
        {   
            this.subsDetails[event.currentTarget.dataset.field] = event.target.value;
       }
       console.log('after fields value==>',JSON.stringify(this.subsDetails));

    }

    handleQuantity(event)
    {
        console.log('subsDetailsClone value==>',JSON.stringify(this.subsDetailsClone));
        console.log('name value==>',event.currentTarget.dataset.field);
        console.log('value==>',event.detail.value);
        this.subsDetails.qtyErrorMsg ='You must choose atleast '+ this.subsDetails.minimumQuantity +' quantity.';
        if(this.subsDetailsClone.incQtyFlag && event.currentTarget.dataset.field == 'quantity')
        {
            if(this.subsDetailsClone.quantity > event.detail.value)
            {
                this.errorMsg = true;
                this.submitbtnDsbl = true;
                this.subsDetails[event.currentTarget.dataset.field] = this.subsDetailsClone.quantity;
            }
            else if(this.subsDetailsClone.quantity == event.detail.value)
            {
                this.submitbtnDsbl = true;
                this.errorMsg = false;
            }
            else
            {
                this.errorMsg = false;
                this.submitbtnDsbl = false;
                this.subsDetails[event.currentTarget.dataset.field] = event.detail.value;
            }
        }
        else if(event.detail.value == 0)
        {
            this.submitbtnDsbl = true;
            this.errorNo = true;
        }
        else if(this.subsDetailsClone.quantity == event.detail.value)
        {
            this.errorNo = false;
            this.subsDetails[event.currentTarget.dataset.field] = event.detail.value;
        }
        else
        {
            this.submitbtnDsbl = false;
            this.errorNo = false;
            this.subsDetails[event.currentTarget.dataset.field] = event.detail.value;
        }
        console.log('fields value==>',JSON.stringify(this.subsDetails));
    }

    handleSubmit()
    {
        this.submitbtnDsbl = true;
        if(this.validateAction()) 
        {
            this.updateSubscriptionLineItem();
        }   
        else
        {
            this.submitbtnDsbl = false; 
        }   
    }

    updateSubscriptionLineItem()
    {
        this.spinner = true;
        updateSubscriptionLineItem({ subsLineItem: this.subsDetails })
          .then(result => {
            console.log('Result', result);
            if(result == 'Success')
            {
                this.spinner = false;
                this.hideModalBox();
                this.showSuccessToast();
            }
            else if(result == 'Error')
            {
                this.spinner = false;
                this.submitbtnDsbl = false;
                this.hideModalBox();
                let msg ='Subscription not updated because maybe subscripption is not sync to the Microsoft Portal.';
                this.showErrorToast(msg);
            }
            else if(result == null)
            {
                this.spinner = false;
                this.submitbtnDsbl = false;
                console.log('result==>',result);
                msg = 'Something went wrong!';
                this.showErrorToast(msg);
            }
            else
            {
                this.spinner = false;
                this.submitbtnDsbl = false;
                console.log('result error==>',result);
                this.showErrorToast(result);
            }
          })
          .catch(error => {
            this.spinner = false;
            this.submitbtnDsbl = false;
            console.error('Error:', error);
            console.error('Error msg:', error.body.fieldErrors.Billing_Frequency__c[0].message);
            this.showErrorToast(error.body.fieldErrors.Billing_Frequency__c[0].message);
        });
    }

    showSuccessToast()
    {
      const event = new ShowToastEvent({
          title: 'Success',
          message: 'Subscription has been successfully updated.',
          variant: 'success',
          mode: 'dismissable'
      });
      this.dispatchEvent(event);
   }

    showErrorToast(massage)
    {
      const evt = new ShowToastEvent({
          title: 'Error',
          message: massage,
          variant: 'error',
          mode: 'dismissable'
      });
      this.dispatchEvent(evt);
    }

    validateAction()
  {
      console.log('Test validation');
      let isValid = true;
      let inputFields = this.template.querySelectorAll('.validate');
      inputFields.forEach(inputField => {
          if(!inputField.checkValidity()) 
          {
              inputField.reportValidity();
              isValid = false;
          }
      });
      return isValid;
  }
}