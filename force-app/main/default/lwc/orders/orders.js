import { LightningElement, api, track } from 'lwc';
import getSubscriptionList from '@salesforce/apex/MySubscriptionController.orders';

export default class Orders extends LightningElement {
    @track openModal = false;
    @api orderDetail;
    @track subsList=[];
    @api recordId ;
    @track spinner = false;

    connectedCallback(){
        console.log('record Id==>',this.recordId);
        this.handleSubscription();
    }

    handleIdClick(event) {  
        const orderId = event.target.dataset.id;
        const totalPrice = event.target.dataset.price;
        const orderName = event.target.dataset.name;
        // console.log('Clicked ID:', this.orderId);
        // console.log('total price:', totalPrice);
        let modal = {
            orderId: orderId,
            currency: 'AUD',
            totalPrice: totalPrice,
            orderName: orderName
        };

        this.orderDetail = modal;
        console.log('modal', JSON.stringify(this.orderDetail));
        this.openModal = true;
    }

    handleSubscription()
    {
        //this.subsList=[];
        this.spinner = true;
        getSubscriptionList({ accountId: this.recordId })
        .then((result) => {
            this.spinner = false;
          console.log('Result' + result.length);
          result.forEach(element => {
            if(element.CreatedDate)
            {
                element.CreatedDate = this.handleDateTime(element.CreatedDate);        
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
            
          });
          this.subsList = result;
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


    closeModal(event)
    {
        this.openModal = event.detail;
    }
}