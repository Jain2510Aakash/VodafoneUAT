import { LightningElement, api, track, wire } from 'lwc';
import manageSubscriptionValidation from '@salesforce/apex/MySubscriptionController.manageSubscriptionValidation';
import updateSubscriptionLineItem from '@salesforce/apex/MySubscriptionController.updateSubscriptionLineItem';
import getSubscriptionLineItem from '@salesforce/apex/MySubscriptionController.getSubscriptionLineItem';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class Subscriptions extends LightningElement {
    
    @track Subscriptions;
    @api recordId;
    @api subsLineItemId;
    @api isAddSubs = false;
    @api isNewCustomer = false;
    @api isManage = false;
    @track isManageRenewal=false;
    @track spinner = false;
    @track spinner1 = false;
    @track status = 'Active';
    @track termDuration= false;
    //@track cancelButton=false;

    get statusOptions() {
      return [
          { label: 'All', value: 'All' },
          { label: 'Active', value: 'Active' },
          { label: 'Pending', value: 'Pending' },
          { label: 'Cancelled', value: 'Deleted' },
          { label: 'Suspended', value: 'Suspended' },
          
      ];
    }

    connectedCallback(){
        console.log('record Id==>',this.recordId);
        //this.handleSubscription(); // Earlier used to this method.
        this.handleSubscriptionLineItem();
    }

    // handleSubscription()
    // {
    //     getSubscriptionList({ accountId: this.recordId })
    //     .then((result) => {
    //       console.log('Result' + JSON.parse(JSON.stringify(result)));
    //       this.Subscriptions = JSON.parse(result);
    //     })
    //     .catch((error) => {
    //         console.log('error' + result);
    //     });
    // }

    refresh()
    {
      this.handleSubscriptionLineItem();
    }

    handleSubscriptionLineItem()
    {
      this.spinner = true;
      getSubscriptionLineItem({ accountId: this.recordId, status: this.status, termDuration: this.termDuration})
        .then((result) => {
          this.spinner = false;
          console.log('Result line item' , result);
          result.forEach(element => {
            if(element.Billing_Frequency__c == 'one_time')
            {
              element.Billing_Frequency__c = 'One Time';
            }
            
            if(element.Category__c == 'OnlineService')
            {
              element.Category__c = 'Online Services';
            }

            if(!element.Auto_Renew__c && element.Billing_Frequency__c != 'One Time' && element.Status__c != 'Deleted' )
            {
              const Enddate = new Date(element.Billing_Cycle_End_Date__c)
              const todayDate = new Date();
  
              // element.Expired_Date = Enddate >= todayDate ? 'Expires on   '+ this.handleDateTime(element.Billing_Cycle_End_Date__c) : 'Expired at   '+ this.handleDateTime(element.Billing_Cycle_End_Date__c);
              element.Expired_Date =this.handleDateTime(element.Billing_Cycle_End_Date__c);
              element.expiredMsg=Enddate >= todayDate ? 'Expires on ': 'Expired at ';
            }
            else if(element.Auto_Renew__c)
            {
              const date = new Date(element.Billing_Cycle_End_Date__c);
              // add a day
              date.setDate(date.getDate() + 1);
              //element.Expired_Date = 'Renews on   '+ this.handleDateTime(date);
              element.Expired_Date =this.handleDateTime(date);
              element.expiredMsg='Renews on ';
            }
            

            if(element.Status__c == 'Expired' || element.Status__c == 'Deleted' || element.Status__c == 'Pending' || element.Term_Duration__c == 'One Time' || element.Is_Trail__c)
            {
              element.isManage = true;
              element.isManageRenewal = true;
              if(element.Status__c != 'Active' && element.Term_Duration__c == 'One Time')
              {
                element.isCancelledBtn = true;
              }
              
            }
            else
            {
              element.isManage = false;
              element.isManageRenewal = false;
              element.isCancelledBtn = false;

            }
            //console.log('term Duration ==>',element.Term_Duration__c);
            if(!element.Term_Duration__c || element.Term_Duration__c == 'One Time')
            {
              element.cancelButton = true;
             // console.log('term Duration ==>',element.Term_Duration__c,'cancel Button value==>',element.cancelButton);
            }
            else
            {
              //console.log('term Duration in else==>',element.Term_Duration__c);
              element.cancelButton = false;
             // console.log('term Duration in else==>',element.Term_Duration__c,'cancel Button value==>',element.cancelButton);
            }

            if(!element.Auto_Renew__c)
            {
              element.isManageRenewal = true;
            }

            if(element.Status__c == 'Deleted')
            {
              element.Status__c = 'Cancelled';
            }
          });
          this.Subscriptions = result;
        })
        .catch((error) => {
          this.spinner = false;
            console.log('error' + result);
        });
    }

    handleDateTime(time)
    {
        const dateTimeString = time;
  
        // Create a Date object from the provided string
        const date = new Date(dateTimeString);
  
        // Extract individual components
        const year = date.getFullYear();
        const month = (date.getMonth() + 1).toString().padStart(2, '0'); // Month is zero-based
        const day = date.getDate().toString().padStart(2, '0');
      
        const formattedDateTime = `${day}-${month}-${year}`; 
        console.log(formattedDateTime);
        return formattedDateTime;
    }

    newSubscription(event)
    {
      this.isAddSubs = true;
    }

    closemodal(event)
    {
        this.isAddSubs = event.detail;
        //this.handleSubscription(); 
        this.handleSubscriptionLineItem();
    }

    handleManage(event)
    {
      this.isManage = true;
      this.subsLineItemId = event.target.dataset.id;
      console.log('productId'+this.subsLineItemId);
    }
    handleManageRenewal(event)
    {
      this.isManageRenewal = true;
      this.subsLineItemId = event.target.dataset.id;
    }

    manageModal(event)
    {
      console.log('manage modal=>',event.detail);
      this.isManage = event.detail;
      this.handleSubscriptionLineItem();
      //console.log('manage modal=>',this.isManage);

    }
    manageRenewalModal(event)
    {
      console.log('manage Renewal modal=>',event.detail);
      this.isManageRenewal = event.detail;
    }
    // testing purposes.
    handleNewCustomer(){
      this.isNewCustomer = true;
    }

    handleStatus(event)
  {
    this.spinner = true;
    this.status = event.target.value;
    console.log('status==>',this.status);
    this.handleSubscriptionLineItem();
  }

  handleTermDuration(event)
  {
    this.spinner = true;
    this.termDuration = event.target.checked;
    console.log('term==>',event.target.checked);
    
    this.handleSubscriptionLineItem();
  }

    newCustomerModal(event)
    {
      console.log('newCustomerModal=>',event.detail);
      this.isNewCustomer = event.detail;
    }
    showInfoToast()
    {
      const event = new ShowToastEvent({
          title: 'Info',
          message: 'There is a delay of up to 4 hours between the time a subscription is activated and when its activation status is updated on the list of customer\'s subscriptions.',
          variant: 'error',
          mode: 'sticky'
      });
      this.dispatchEvent(event);
   }

    handleCancelSubs(event)
    {
      const subsId = event.target.dataset.id;
      console.log('subscription Id',subsId);
      this.handleApexMethod(subsId);

    }

    handleApexMethod(subscriptionId)
    {
      this.spinner1 = true;
      console.log('apex method call==>',subscriptionId);
        manageSubscriptionValidation({ subsLineItemId: subscriptionId })
          .then(result => {
            
            console.log('Validation Result', result);
            this.subsDetails = result;
      
            if(!this.subsDetails.flag)
            {
                //this.status = 'Deleted';
                this.subsDetails.status = 'Deleted';
                console.log('After status change==>', this.subsDetails);
                this.updateSubscriptionLineItem();
            }
            else
            {
              this.spinner1 = false;
              errorMsg = 'You passed 7 days\'s window of cancellation.';
              this.showErrorToast(errorMsg);
            }

          })
          .catch(error => {
            this.spinner1 = false;
            console.error('Error:', error);
            this.showErrorToast(error);
        });
    }

    updateSubscriptionLineItem()
    {
        updateSubscriptionLineItem({ subsLineItem: this.subsDetails })
          .then(result => {
            console.log('update Result', result);
            this.spinner1 = false;
            if(result == 'Success')
            {
                this.showSuccessToast();
            }
            else if(result == 'Error')
            {
                let msg ='Subscription not updated because maybe subscripption is not sync to the Microsoft Portal.';
                this.showErrorToast(msg);
            }
            else if(result == null)
            {
                console.log('result==>',result);
                msg = 'Something went wrong!';
                this.showErrorToast(msg);
            }
            else
            {
                console.log('result error==>',result);
                this.showErrorToast(result);
            }
          })
          .catch(error => {
            this.spinner1 = false;
            this.showErrorToast(error.body.fieldErrors.Billing_Frequency__c[0].message);
        });
    }

    showSuccessToast()
   {
     const event = new ShowToastEvent({
         title: 'Success',
         message: 'Subscription has been cancelled successfully.',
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
}