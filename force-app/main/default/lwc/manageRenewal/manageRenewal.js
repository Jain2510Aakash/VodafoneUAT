import { LightningElement,track,api} from 'lwc';
import getDetails from '@salesforce/apex/ManageRenewal.getDetails';
import getBillingOption from '@salesforce/apex/ManageRenewal.getBillingOption';
import updateRenewal from '@salesforce/apex/ManageRenewal.updateRenewal';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class ManageRenewal extends LightningElement 
{
    @api recordId;
    @track spinner=false;
    @track  subsDetails;
    @track termOptions=[];
    @track isShow=false;
    @track billingOptions=[];
    @track errorMsg='';
    @track renewalDate;
    @track deletebtnDsbl = false;
    //Term
    @track oldTerm;
    @track oldTermName;
    @track changedOldTerm;
    @track changedTerm;

    //Frequency
    @track oldBillingFrequency;
    @track changedOldBillingFrequency;
    @track changedOldBillingFrequencyPopulating;
    @track changedBillingFrequency;

    //Quantity
    @track oldQnt;
    @track changedOldQuantity;
    @track changedQuantity;
    @track supportedBillingFrequency;

    @track catalogId='';
    @track msCustomerId='';
    @track msSubscriptionId='';

    @track submitbtnDsbl=true;

    connectedCallback()
    {
        console.log('manageRenewal recordId==>',this.recordId);
        this.getDetails();
    }
    
    hideModalBox() 
    {  
        const closeModal = new CustomEvent("managerenewalmodel", {
            detail : false
        });
        this.dispatchEvent(closeModal);
    }
    getDetails()
    {
        this.spinner=true;
        getDetails({recordId:this.recordId})
        .then(res=>{
            console.log('data= '+JSON.stringify(res));
            this.subsDetails=res.obj;
            this.msCustomerId=this.subsDetails.Account__r.Microsoft_ID__c;
            this.msSubscriptionId=this.subsDetails.SubscriptionId__c;
            console.log('auto renewal==>',this.subsDetails.Auto_Renew__c);
            this.renewalDate = this.subsDetails.Auto_Renew__c ? 'Upcoming scheduled change on '+this.getFormatedDates(this.subsDetails.Billing_Cycle_End_Date__c):'';
            console.log('renewal Date==>', this.renewalDate);
            if(res.obj.scheduled_Next_Term_Duration__c && res.obj.scheduled_Next_Billing_Cycle__c && res.obj.scheduled_Next_Quantity__c)
            {
                this.deletebtnDsbl = true;
            }
            // if(this.subsDetails.Account__r.BillingCountryCode==='AU')
            // {
            //     this.catalogId=this.subsDetails.CatalogItemId_AU__c;
            // }
            // else
            // {
                this.catalogId=this.subsDetails.CatalogItemId__c;
            //}
            this.oldTerm=res.obj.Term_Duration__c;
            this.changedOldTerm=res.obj.scheduled_Next_Term_Duration__c;
            this.oldBillingFrequency=res.obj.Billing_Frequency__c;
            this.changedOldBillingFrequency=res.obj.scheduled_Next_Billing_Cycle__c;
            this.changedOldBillingFrequencyPopulating=res.obj.scheduled_Next_Billing_Cycle__c;
            this.oldQnt=res.obj.Quantity__c;
            this.changedOldQuantity=res.obj.scheduled_Next_Quantity__c;            
            if(!this.changedOldQuantity)
            {
                this.changedOldQuantity=this.oldQnt;
            }
            this.supportedBillingFrequency= this.subsDetails.Product__r.Supported_Billing_Frequency__c;
            this.errorMsg='There should be at least '+this.subsDetails.Product__r.Minimum_Quantity__c+' quantity';
            if(this.oldTerm=='P1Y')
            {
                this.oldTermName='Annual';
            }
            else if(this.oldTerm=='P3Y')
            {
                this.oldTermName='Triennial';
            }
            else if(this.oldTerm=='P1M')
            {
                this.oldTermName='Monthly';
            }            
            console.log('data qnt= '+this.changedOldBillingFrequency);
            if(this.changedOldTerm)
            {
                this.getBillingOption(this.changedOldTerm);
            }
            this.termOptions=res.termOptions;
            this.isShow=true;
            this.spinner=false;
        })
        .catch(error=>{
            console.log('get details error= '+JSON.stringify(error));
            this.spinner=false;
        })
    }
    getBillingOption(term)
    {
        this.spinner=true;
        console.log('supportedBillingFrequency= '+this.supportedBillingFrequency);
        getBillingOption({term:term,supportedBillingFrequency:this.supportedBillingFrequency})
        .then(res=>{
            this.billingOptions=res;
            console.log('test term my= ss');
            if(this.changedTerm==='P1M')
            {
                this.changedOldBillingFrequencyPopulating='Monthly';
                this.changedBillingFrequency='Monthly';
                console.log('test term my= '+this.changedOldBillingFrequency+' '+this.changedBillingFrequency);
            }
            else
            {
                this.changedOldBillingFrequencyPopulating=this.changedOldBillingFrequency;
                this.changedBillingFrequency='';
                console.log('test term my= '+this.changedOldBillingFrequency+' '+this.changedBillingFrequency);
            }
            this.spinner=false;
        })
        .catch(error=>{
            this.spinner=false;
            console.log('get billing option error='+JSON.stringify(error));
        })
    }

     getFormatedDates(dt)
    {
        const originalDate = new Date(dt);

        const nextDay = new Date(originalDate);
        nextDay.setDate(originalDate.getDate() + 1);

        // const dd = String(nextDay.getDate()).padStart(2, '0');
        // const mm = String(nextDay.getMonth() + 1).padStart(2, '0'); // January is 0!
        // const yyyy = nextDay.getFullYear();

        // const formattedDate = `${dd}-${mm}-${yyyy}`;
        // Format the next day with day name in "dd-mm-yyyy" format
        const options = { weekday: 'long', month: 'long', day: 'numeric', year: 'numeric' };
        const formattedNextDay = nextDay.toLocaleDateString('en-US', options);
        console.log(formattedNextDay);
        return formattedNextDay;
    }
    handleTermInputs(event)
    {
        console.log('Term= '+event.target.value);
        this.changedTerm='';
        this.changedBillingFrequency='';
        if(event.target.value!=this.oldTerm && event.target.value!=this.changedOldTerm)
        {
            this.changedTerm=event.target.value;            
            this.getBillingOption(this.changedTerm);
        }
        else
        {
            this.changedOldBillingFrequencyPopulating='';
        }
        this.makeButtonVisible();
    }
    handleFreqInputs(event)
    {
        console.log('Frequency= '+event.target.value);
        this.changedBillingFrequency='';
        if(event.target.value!=this.oldBillingFrequency && event.target.value!=this.changedOldBillingFrequency)
        {
            this.changedBillingFrequency=event.target.value;
        }
        this.makeButtonVisible();
    }
    handleQuantity(event)
    {
        this.changedQuantity='';
        if(event.target.value && event.target.value>0 && event.target.value!=this.oldQnt && event.target.value!=this.changedOldQuantity)
        {
            this.changedQuantity=event.target.value;
        }
        this.makeButtonVisible();
    }
    makeButtonVisible()
    {
        this.submitbtnDsbl=true;
        if(this.changedBillingFrequency || this.changedQuantity || this.changedTerm)
        {
            this.submitbtnDsbl=false;
        }
    }

    handleSubmit()
    {
        this.spinner=true;
        if(this.validateAction())
        {
            console.log("success= 14");           
            let qnt=parseInt(this.oldQnt);
            if(this.changedOldQuantity)
            {
                qnt=parseInt(this.changedOldQuantity);
            }
            if(this.changedQuantity)
            {
                qnt=parseInt(this.changedQuantity);
            }
            let term=this.oldTerm;
            if(this.changedOldTerm)
            {
                term=this.changedOldTerm;
            }
            if(this.changedTerm)
            {
                term=this.changedTerm;
            }
            let freq=this.oldBillingFrequency;
            if(this.changedOldBillingFrequency)
            {
                freq=this.changedOldBillingFrequency;
            }
            if(this.changedBillingFrequency)
            {
                freq=this.changedBillingFrequency;
            }
            console.log("success= 15"+this.catalogId);
            let catData=this.catalogId.split(":");     
            console.log("success= 17"+this.catalogId);   
            const data={productId:catData[0],skuId:catData[1],availabilityId:catData[2],billingCycle:freq,termDuration:term};
            const dataObj={Id:this.recordId,scheduled_Next_Billing_Cycle__c:freq,scheduled_Next_Term_Duration__c:term,scheduled_Next_Quantity__c:qnt};
            console.log("success= 16");
            this.updateRenewal(data,qnt,dataObj,false);
        }
        else
        {
            this.spinner=false;
        }
    }
    updateRenewal(data,qnt,dataObj,isDelete)
    {
        let msg;
        console.log("success= 1111"+JSON.stringify(data));
        updateRenewal({product:JSON.stringify(data),quantity:qnt,id:this.recordId,msCusId:this.msCustomerId,msSubId:this.msSubscriptionId,sublObj:JSON.stringify(dataObj),isDelete:isDelete})
        .then(res=>{
            console.log("success= ");
            if(res == 'Success'){
             msg ='Subcription manage renewal updated successfully.';
              this.showSuccessToast(msg);
            }else{
                msg = res;
                this.showErrorToast(msg);
            }
            this.hideModalBox();
            this.spinner=false;
           
        })
        .catch(error=>{
            console.log("update error= "+JSON.stringify(error));
            this.spinner=false;
            this.showErrorToast(msg);
        })
    }

    handleDelete()
    {
        this.spinner=true;
        console.log("handleDelete"+this.catalogId);
        let catData=this.catalogId.split(":"); 
        const data={productId:catData[0],skuId:catData[1],availabilityId:catData[2],billingCycle:this.oldBillingFrequency,termDuration:this.oldTerm};
        const dataObj={Id:this.recordId,scheduled_Next_Billing_Cycle__c:'',scheduled_Next_Term_Duration__c:'',scheduled_Next_Quantity__c:0};
        console.log("handleDelete success");
        this.updateRenewal(data,this.oldQnt,dataObj,true);
    }

    showSuccessToast(msg)
    {
      const event = new ShowToastEvent({
          title: 'Success',
          message: msg,
          variant: 'success',
          mode: 'dismissable'
      });
      this.dispatchEvent(event);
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
    showErrorToast(msg)
    {
      const evt = new ShowToastEvent({
          title: 'Error',
          message: msg,
          variant: 'error',
          mode: 'dismissable'
      });
      this.dispatchEvent(evt);
    }
}