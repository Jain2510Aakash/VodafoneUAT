import { LightningElement,api,track,wire } from 'lwc';
import productLineItem from '@salesforce/apex/OrderDetailsController.getAllSubscriptionLineItem';
export default class OrderDetails extends LightningElement {
    
    @api order;
    @track orderId;
    @track products;
    // @track currency;
    // @track totalPrice;

    connectedCallback()
    {
        console.log('Order Id==>',this.order);
        this.orderId = this.order.orderId;
        this.currency = this.order.currency;
        this.totalPrice = this.order.totalPrice;
        this.handleGetAllSubscriptionLineItem();
    }

    handleGetAllSubscriptionLineItem()
    {
        productLineItem({ orderId: this.orderId })
          .then(result => {
            console.log('Result', result);
            result.forEach(element => {
              if(element.Billing_Frequency__c == 'one_time')
              {
                element.Billing_Frequency__c = 'One Time';
              }
              
              if(element.Category__c == 'OnlineService')
              {
                element.Category__c = 'Online Services';
              }
            });
            this.products = result;
            console.log('product', this.products);
          })
          .catch(error => {
            console.error('Error:', error);
        });
    }

   hideModalBox(event)
    {
        const closeModal = new CustomEvent("modal", {
            detail : false
          });
          this.dispatchEvent(closeModal);
    }

}