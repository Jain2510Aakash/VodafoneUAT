import { LightningElement, api, track, wire } from 'lwc';
import allSubscriptionLineItem from '@salesforce/apex/MySubscriptionController.allSubscriptionLineItem';
import manageSubscriptionValidation from '@salesforce/apex/MySubscriptionController.manageSubscriptionValidation';
import updateSubscriptionLineItem from '@salesforce/apex/MySubscriptionController.updateSubscriptionLineItem';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import Id from "@salesforce/user/Id";
export default class MySubscriptions extends LightningElement {

  @track value = '25';  
  @track searchTerm;   
  @track Subscriptions; //All records available in the data table
  @api recordId;
  @track spinner = false;
  @track spinner1 = false;
  @track status = 'Active';
  @track termDuration= false;
  //@track userId = '005BI000001uAwzYAE';
  @track userId = Id;
  @api isManage = false;
  @track isManageRenewal=false;
    //records = []; //All records available in the data table
    totalRecords = 0; //Total no.of records
    pageSize; //No.of records to be displayed per page
    totalPages; //Total no.of pages
    pageNumber = 1; //Page number    
    recordsToDisplay = []; //Records to be displayed on the page

  get options() {
    return [
        { label: '5', value: '5' },
        { label: '10', value: '10' },
        { label: '25', value: '25' },
        { label: '50', value: '50' },
        { label: '75', value: '75' },
        { label: '100', value: '100' },
    ];
}

  get statusOptions() {
    return [
        { label: 'All', value: 'All' },
        { label: 'Active', value: 'Active' },
        { label: 'Pending', value: 'Pending' },
        { label: 'Cancelled', value: 'Deleted' },
        { label: 'Suspended', value: 'Suspended' },
        
    ];
  }

  get bDisableFirst() {
    return this.pageNumber == 1;
  }

  get bDisableLast() {
    return this.pageNumber == this.totalPages;
  }

  connectedCallback(){
      console.log('record Id==>',this.userId);
      //this.handleSubscription(); // Earlier used to this method.
      this.handleSubscriptionLineItem();
  }


  handleSubscriptionLineItem()
  {
    this.spinner = true;
    allSubscriptionLineItem({ userId: this.userId, searchParam: this.searchTerm , status : this.status, termDuration: this.termDuration})
      .then((result) => {
        console.log('Result line item' , result);
        this.spinner = false;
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

            element.Expired_Date =this.handleDateTime(element.Billing_Cycle_End_Date__c);
            element.expiredMsg=Enddate >= todayDate ? 'Expires on ': 'Expired at ';
          }
          else if(element.Auto_Renew__c)
          {
            const date = new Date(element.Billing_Cycle_End_Date__c);
            // add a day
            date.setDate(date.getDate() + 1);
            element.Expired_Date = this.handleDateTime(date);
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
        this.totalRecords = result.length; // update total records count    
        //this.handleRecordsPerPage();             
        this.pageSize = this.value; //set pageSize with default value as first option
        this.paginationHelper(); // call helper menthod to update pagination logic 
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
      // const hour = date.getHours().toString().padStart(2, '0');
      // const minute = date.getMinutes().toString().padStart(2, '0');
      // const second = date.getSeconds().toString().padStart(2, '0');
      // // Determine AM or PM
      // const amOrPm = hour >= 12 ? 'PM' : 'AM';
      // // Convert to 12-hour format
      // const hour12 = (hour % 12) || 12;
      // Create the desired date and time format
      const formattedDateTime = `${day}-${month}-${year}`; 
      console.log(formattedDateTime);
      return formattedDateTime;
  }

  handleManage(event)
  {
    this.isManage = true;
    const productId = event.target.dataset.id;
    this.recordId = productId;
    console.log('productId'+productId);
    console.log('Products===>>>'+this.products);
    let index = this.products.findIndex(item => item.productId == productId);
  }

  manageModal(event)
  {
      console.log('manage modal=>',event.detail);
      this.isManage = event.detail;
      //console.log('manage modal=>',this.isManage);
      this.handleSubscriptionLineItem();

  }

  handleSearchChange(event)
  {
    //this.handleRecordsPerPage();
      this.searchTerm = event.target.value;
      console.log('ssearch==>',this.searchTerm); 
      console.log('page size==>',this.value); 
      this.handleSubscriptionLineItem(); 
  }

  handleRecordsPerPage(event)
  {
    this.value = event.target.value;
    this.pageSize = this.value;
    console.log('page size==>',this.pageSize);
    this.paginationHelper();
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

  previousPage()
  {
    this.pageNumber = this.pageNumber - 1;
    this.paginationHelper();
  }

  nextPage() 
  {
    this.pageNumber = this.pageNumber + 1;
    this.paginationHelper();
  }

  firstPage() 
  {
    this.pageNumber = 1;
    this.paginationHelper();
  }

  lastPage() 
  {
    this.pageNumber = this.totalPages;
    this.paginationHelper();
  }

  // JS function to handel pagination logic 
  paginationHelper() 
  {
    this.recordsToDisplay = [];
    // calculate total pages
    this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
    // set page number 
    if (this.pageNumber <= 1) {
        this.pageNumber = 1;
    } else if (this.pageNumber >= this.totalPages) {
        this.pageNumber = this.totalPages;
    }

    // set records to display on current page 
    for (let i = (this.pageNumber - 1) * this.pageSize; i < this.pageNumber * this.pageSize; i++) {
        if (i === this.totalRecords) {
            break;
        }
        this.recordsToDisplay.push(this.Subscriptions[i]);
    }
  }

  handleManageRenewal(event)
  {
    this.isManageRenewal = true;
    this.subsLineItemId = event.target.dataset.id;
  }

  manageRenewalModal(event)
  {
    console.log('manage Renewal modal=>',event.detail);
    this.isManageRenewal = event.detail;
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