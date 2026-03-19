import { LightningElement,track, api } from 'lwc';
import My_Resource from '@salesforce/resourceUrl/quotebanner';
import updateQuoteStatus from '@salesforce/apex/ICTQuoteController.quoteUpdateAction';
import getQuoteDetails from '@salesforce/apex/ICTQuoteController.getQuoteDetails';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';

export default class QuoteApprovalRequest extends LightningElement {
    @api recordId;
    @track vodalogo=My_Resource;

    connectedCallback()
    {
        this.getQuoteDtl();
    }

    @track quoteDetails;
    @track showAllData=false;
    @track quoteObj=false;
    @track userRole='';
    @track spinner=true;
    @track isError=false;
    @track disableButton=false;
    @track ShowModal=false;
    @track recordTypeName='';
    getQuoteDtl()
    {
        getQuoteDetails({recordId:this.recordId})
        .then(res=>{   
            console.log('record data= '+ JSON.stringify(res[0]));   
            if(res.length>0)
            {
                this.quoteDetails=res[0];
                this.quoteObj=res[0].quoteObj;
                if(this.quoteObj.Owner.UserRoleId)
                {
                    this.userRole=this.quoteObj.Owner.UserRole.Name;
                }
                if(this.quoteObj.RecordTypeId)
                {
                    this.recordTypeName=this.quoteObj.RecordType.Name;
                }
                if(this.quoteObj.QuoteLineItems)
                {
                    this.quoteObj.QuoteLineItems.forEach(element => {
                        element.priceTypeM = element.Product2.Price_Type__c=='Monthly'?true:false;
                        element.priceTypeO = element.Product2.Price_Type__c=='One Time'?true:false;
                    });
                }

                console.log('record data1= '+ JSON.stringify(res[0]));
                this.showAllData=true;
            }
            else
            {
                const event = new ShowToastEvent({
                    title: 'Quote Is Expired',
                    message: 'Your Quote is expired. For more details please contact with vodafone services...',
                    variant: 'error',
                    mode: 'dismissable'
                });
                this.dispatchEvent(event);
            }
            this.spinner=false;
        })
        .catch(error=>{
            console.log('error= '+ JSON.stringify(error));
        })
    }


    handleAccept()
    {
        this.disableButton=true;
        this.quoateAction('Accepted','');
    }

    handleReject()
    {
        this.ShowModal=true;
        this.disableButton=true;
        console.log('Reject');
    }

    confirmRejectn()
    {
        let nameCmp = this.template.querySelector(".reason");
        console.log('my value',nameCmp.value)
        if (!nameCmp.value || nameCmp.value.trim() == "" || !nameCmp.value==undefined) 
        {
            this.isError=true;
        }
        else 
        {
            this.isError=false;
            this.quoateAction('Denied',nameCmp.value);                
        }
    }

    quoateAction(status,reasion)
    {
        this.spinner=true;
        const obj={Id:this.recordId,Status:status,Quote_Reject_Reason__c:reasion}
        updateQuoteStatus({obj:obj})
        .then(res=>{
            this.showToast(status,'success');
            this.spinner=false;
        })
        .catch(error=>{
            console.log('update action error=> '+ JSON.stringify(error));    
            this.disableButton=false;        
            this.spinner=false;
            //this.showToastRejection(status,variant,'Success');
        })
    }

    showToast(status,variant)
    {
        console.log('Accept 2');
        this.ShowModal=false;
        const event = new ShowToastEvent({
            title: 'Quote '+status,
            message: 'Quote '+status+' Sucessfully...',
            variant: variant,
            mode: 'dismissable'
        });
        this.dispatchEvent(event);

    }

    closeModal()
    {
        this.ShowModal=false;
        this.disableButton=false;
    }
}