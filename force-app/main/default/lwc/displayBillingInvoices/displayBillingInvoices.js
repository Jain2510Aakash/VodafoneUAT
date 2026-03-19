import { LightningElement, api, track, wire } from 'lwc';
import getAllInvoices from '@salesforce/apex/BillingInvoicesController.getAllInvoices';
 
const columns = [
        { label: 'Billing Invoice Name', fieldName: 'Name', hideDefaultActions:"true"},
        { label: 'Product Name', fieldName: 'Product_Name__c', hideDefaultActions:"true"},
        { label: 'Is Active', fieldName: 'Is_Active__c', hideDefaultActions:"true"},
        { label: 'Billing Frequency', fieldName: 'Billing_Frequency__c', hideDefaultActions:"true"},
        { label: 'Term Duration', fieldName: 'Term_Duration__c', hideDefaultActions:"true"},
        { label: 'Quantity', fieldName: 'Quantity__c', hideDefaultActions:"true"},
        { 
            label: 'Billing Price(AUD)', fieldName: 'Billing_Price__c', hideDefaultActions:"true", type: 'currency',
            typeAttributes: 
            {
                 maximumFractionDigits: '2',
                currencyCode: {
                    fieldName: "AUD"
                }, 
                currencyDisplayAs:"code"
            }
        },
        { 
            label: 'Start Date', fieldName: 'Billing_Start_Date__c', hideDefaultActions:"true",type: 'date',
            typeAttributes:{month:'2-digit',day:'2-digit',year:'numeric'}
        },
        { 
            label: 'End Date', fieldName: 'Billing_End_Date__c', hideDefaultActions:"true",type: 'date',
            typeAttributes:{month:'2-digit',day:'2-digit',year:'numeric'}
        }
    ];
export default class DisplayBillingInvoices extends LightningElement {
    @api recordId;
    @track billinglist;
   
    connectedCallback(){
        console.log('record Id==>',this.recordId);
        this.handleBillingInvoices();
    }

    handleBillingInvoices(){
      getAllInvoices({ accountId: this.recordId })
        .then((result) => {
          console.log('Result line item =====' , result);
          this.billinglist = result;
           console.log('Result this.data s=====' , this.billinglist );
         
          this.columns = columns;

        })
        .catch((error) => {
            console.log('error' + result);
        });
    }
}