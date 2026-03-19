import { LightningElement,track,api } from 'lwc';
import getInvoiceList from '@salesforce/apex/InvoiceController.getInvoiceList';
import getOppLineItem from '@salesforce/apex/InvoiceController.getOppLineItem';
import saveInvoice from '@salesforce/apex/InvoiceController.saveInvoice';
import sendInvoiceToCustomer from '@salesforce/apex/InvoiceController.sendInvoiceToCustomer';
import depositTerm from '@salesforce/label/c.Security_Term_Deposit_Month';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
export default class InvoiceDetail extends NavigationMixin(LightningElement) 
{
    @api recordId;
    @track spinner=false;
    @track showModel=false;
    @track invoiceList=[];
    @track invoiceLineItem=[];
    @track dTerm=depositTerm;
    @track isCreateInvoice=true;

    connectedCallback()
    {
        this.getInvoiceList();
    }
    getInvoiceList()
    {
        this.spinner=true;
        getInvoiceList({recordId:this.recordId})
        .then(res=>{
            res.forEach(item=>{
                if(item.Status__c!='Approved')
                {
                    item.sendInvShow=false;
                }
                else
                {
                    item.sendInvShow=true;
                }
                if(item.Status__c!='Rejected')
                {
                    this.isCreateInvoice=false;
                }
            })
            this.invoiceList=res;
            this.spinner=false;
        })
        .catch(error=>{
            console.log('invoice list error= '+JSON.stringify(error));
            this.spinner=false;
        })
    }

    getOppLineItem()
    {
        getOppLineItem({recordId:this.recordId})
        .then(res=>{
            if(res.length>0)
            {
                let data=[];
                res.forEach(item=>{
                    var totalAmt=parseFloat((item.Quantity*parseInt(depositTerm)*item.Unit_Price__c).toFixed(2));
                    let val={Id:null,Product__c:item.Product2Id,ProductName:item.Product2.Name,ProductCode:item.ProductCode,Term__c:parseInt(depositTerm),Unit_Price__c:item.Unit_Price__c,
                        Quantity__c:item.Quantity,Sub_Total__c:totalAmt};
                    data.push(val);
                })   
                this.invoiceLineItem= data;      
                this.showModel=true;             
            }      
            else
            {
                this.showToast('Error!','There is no Product Line Item.','error');
            }                 
        })
        .catch(error=>{
            console.log('line item error= '+JSON.stringify(error));
        })
    }

    openInvoiceModel()
    {
        if(this.isCreateInvoice)
        {
            this.getOppLineItem();
        }
        else
        {
            this.showToast('Error!','You can not create more invoice.','error');
        }

    }
    deleteItem(event)
    {
        if(this.invoiceLineItem.length>1)
        {
            let index = event.target.dataset.id;
            let data=this.invoiceLineItem;
            data.splice(index, 1);  
            this.invoiceLineItem=data;
        }     
    }
    closeModel()
    {
        this.showModel=false;
        this.invoiceLineItem=[];
    }
    showToast(title,msg,errtype) 
    {
        const event = new ShowToastEvent({
            title: title,
            message:msg,
            variant:errtype
        });
        this.dispatchEvent(event);
    }

    handleChange(event)
    {
        let index = event.target.dataset.id;
        let value = event.target.value;
        if(value)
        {
            var totalAmt=parseFloat((this.invoiceLineItem[index].Quantity__c*parseInt(value)*this.invoiceLineItem[index].Unit_Price__c).toFixed(2));
            this.invoiceLineItem[index].Term__c=value;
            this.invoiceLineItem[index].Sub_Total__c=totalAmt;
        }
        else
        {
            event.target.value=parseInt(depositTerm);
            var totalAmt=parseFloat((this.invoiceLineItem[index].Quantity__c*parseInt(depositTerm)*this.invoiceLineItem[index].Unit_Price__c).toFixed(2));
            this.invoiceLineItem[index].Term__c=parseInt(depositTerm);
            this.invoiceLineItem[index].Sub_Total__c=totalAmt;
        }

    }
    saveAction()
    {
        this.spinner=true; 
        if(this.validateAction())
        {
            console.log('data= '+JSON.stringify(this.invoiceLineItem));
            saveInvoice({recordId:this.recordId,invItem:JSON.stringify(this.invoiceLineItem)}) 
            .then(res=>{
                this.showToast('Success','Invoice Record created successfully...!','success');
                this.getInvoiceList();
                this.spinner=false;
                this.closeModel();
            })
            .catch(error=>{
                console.log('insert record error= '+JSON.stringify(error));
                this.spinner=false;
            });
        }  
        else
        {
            this.spinner=false;
        }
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
    sendInvoiceToCustomer(event)
    {
        this.spinner=true;
        sendInvoiceToCustomer({recordId:event.target.value})
        .then(res=>{
            this.showToast('Success','Invoice sent successfully...!','success');
            this.spinner=false;
        })
        .catch(error=>{
            console.log('email error= '+JSON.stringify(error));
            this.spinner=false;
        })        
    }

    navigateToVisualForcePage(event) 
    {
        this[NavigationMixin.GenerateUrl]({
            type: 'standard__webPage',
            attributes: {
                url: '/apex/VFPNG_Security_DepositVF?id=' + event.target.value
            }
        }).then(generatedUrl => {
            window.open(generatedUrl);
        });
    }
    openDetailLayout(event)
    {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: event.target.dataset.trasId,
                objectApiName: 'Invoice__c',
                actionName: 'view'
            },
        });
    }
}