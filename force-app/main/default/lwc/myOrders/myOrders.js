import { LightningElement,track,api } from 'lwc';
import Id from "@salesforce/user/Id";
import getSubscriptionList from '@salesforce/apex/MySubscriptionController.allOrders';
export default class MyOrders extends LightningElement {
    @track value = '25';  
    @track searchTerm;
    @api orderDetail;
    @api openModal = false;
    @track userId = Id;
    @track spinner = false;
    totalRecords = 0; //Total no.of records
    pageSize; //No.of records to be displayed per page
    totalPages; //Total no.of pages
    pageNumber = 1; //Page number    
    recordsToDisplay = []; //Records to be displayed on the page

  get options()
  {
    return [
        { label: '5', value: '5' },
        { label: '10', value: '10' },
        { label: '25', value: '25' },
        { label: '50', value: '50' },
        { label: '75', value: '75' },
        { label: '100', value: '100' },
    ];
  }

  get bDisableFirst()
  {
    return this.pageNumber == 1;
  }

  get bDisableLast()
  {
    return this.pageNumber == this.totalPages;
  }

  connectedCallback()
  {
    console.log('userId Id==>',this.userId);
    this.handleSubscription();
  }

    handleIdClick(event) {  
        const orderId = event.target.dataset.id;
        const totalPrice = event.target.dataset.price;
        const orderName = event.target.dataset.name;
        console.log('Clicked ID:', orderId);
        console.log('total price:', totalPrice);
        let modal = {
            orderId: orderId,
            currency: 'AUD',
            totalPrice: totalPrice,
            orderName: orderName
        };

        this.orderDetail = modal;
        console.log('my order', JSON.stringify(this.orderDetail));
        this.openModal = true;
    }

handleSubscription()
{
    //this.subsList=[];
    this.spinner = true;
    getSubscriptionList({ userId: this.userId, searchParam: this.searchTerm })
    .then((result) => {
      this.spinner = false;
      console.log('Result' + result.length);
      result.forEach(element => {
        if(element.CreatedDate)
        {
            element.CreatedDate = this.handleDateTime(element.CreatedDate);
            //console.log('Status==>',element.Subscription_Line_Items__r[0].Id);
        }
        if(element.Billing_Frequency__c ==='one_time')
        {
            element.Billing_Frequency__c ='One Time';
        }        
        if(element.Subscription_Line_Items__r && element.Subscription_Line_Items__r.length>0)
        {
            let size = element.Subscription_Line_Items__r.length;
            let count=0;
            element.Subscription_Line_Items__r.forEach(item =>{
                console.log('Status==>',item.Status__c,'==size==',size);
                element.status = 'Completed';
                element.statusCompleteFlag = true;
                element.statusPendingFlag = false;
                element.statusCancelFlag = false;
                if(item.Status__c === 'Pending')
                {
                    element.status = 'Pending';
                    element.statusPendingFlag = true;
                    element.statusCompleteFlag = false;
                    element.statusCancelFlag = false;
                }
                    if(item.Status__c === 'Deleted')
                {
                    count++
                    if(size == count)
                    {
                    element.status = 'Cancelled';
                    element.statusCancelFlag = true;
                    element.statusPendingFlag = false;
                    element.statusCompleteFlag = false;
                    }
                }
            });
        }
        // console.log('Stop==>',element.status);
        
      });
      console.log('Parent Stop==>',JSON.parse(JSON.stringify(result)));
      this.subsList = result;
     // console.log('After Parent Stop==>',JSON.parse(JSON.stringify(this.subsList)));
      this.totalRecords = result.length; // update total records count                 
      this.pageSize = this.value; //set pageSize with default value as first option
      this.paginationHelper(); // call helper menthod to update pagination logic 
      console.log('subsList==>',JSON.stringify(this.subsList));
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
        const hour = date.getHours().toString().padStart(2, '0');
        const minute = date.getMinutes().toString().padStart(2, '0');
        const second = date.getSeconds().toString().padStart(2, '0');
        // Determine AM or PM
        const amOrPm = hour >= 12 ? 'PM' : 'AM';
        // Convert to 12-hour format
        const hour12 = (hour % 12) || 12;
        // Create the desired date and time format
        const formattedDateTime = `${day}-${month}-${year} ${hour12}:${minute}:${second} ${amOrPm}`;

        console.log(formattedDateTime);
        return formattedDateTime;
    }

    handleSearchChange(event)
    {
        this.searchTerm = event.target.value;
        console.log('ssearch==>',this.searchTerm); 
        this.handleSubscription(); 
    }
    handleRecordsPerPage(event)
    {
        this.value = event.target.value;
        this.pageSize = this.value; //set pageSize with default value as first option
        console.log('page size==>',this.pageSize);
        this.paginationHelper();
    }

    closeModal(event)
    {
        this.openModal = event.detail;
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
            this.recordsToDisplay.push(this.subsList[i]);
        }
    }

}