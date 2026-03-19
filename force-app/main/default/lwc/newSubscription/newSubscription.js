import { LightningElement, api, track, wire } from 'lwc';
import getproductList from '@salesforce/apex/NewSubscriptionController.fetchAllProducts';
import createSubscription from '@salesforce/apex/NewSubscriptionController.newSubscription';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import Id from "@salesforce/user/Id";
// All picklist Values
import { getPicklistValuesByRecordType } from 'lightning/uiObjectInfoApi';
import Subscription_Line_Item from '@salesforce/schema/Subscription_Line_Item__c';
import Billing_Frequency from "@salesforce/schema/Subscription_Line_Item__c.Billing_Frequency__c";


export default class NewSubscription extends LightningElement {
    
    @track products=[];
    @track userId = Id;
    @api recordId;
    @track prodLst=[];
    @track searchValue;
    @track spinner = false;
    @track category = 'All';
    @track term = 'All';
    @track segment = 'All';
    @track addOn = false;
    @track isNextDisbl = true;
    @track isHeader = true;
    @track isAddProductHeader = true;
    @track firstSection = 'slds-m-around_medium slds-show';
    @track secondSection = 'slds-m-around_medium slds-hide';
    @track errorMsg = 'slds-m-around_medium slds-hide';
    @track confirmBtnDisble = false;
    @track billingOptions;
    @track showList=false;
    @track segmentDsbl = false;
    // get billingOptions() {
    //     return [
    //         // { label: '--None--', value: '--None--' },
    //         { label: 'Monthly', value: 'Monthly' },
    //         { label: 'Annual', value: 'Annual' },
    //         { label: 'Triennial', value: 'Triennial' },
    //     ];
    // }

    get categoryOptions()
    {
        return [
            { label: 'All', value: 'All' },
            { label: 'Software', value: 'Software' },
            { label: 'Online Services', value: 'OnlineService' },
        ];
    }

    get termOptions()
    {
        return [
            { label: 'All', value: 'All' },
            { label: 'Monthly', value: 'P1M' },
            { label: 'Yearly', value: 'P1Y' },
            { label: 'Triennial', value: 'P3Y' },
            { label: 'One Time', value: 'One Time' },
        ];
    }

    get segmentOptions()
    {
        return [
            { label: 'All', value: 'All' },
            { label: 'Charity', value: 'nonprofit' },
            { label: 'Commercial', value: 'Commercial' },
            { label: 'Education', value: 'Education' },
            
        ];
    }

    connectedCallback(){
        console.log('record Id child==>',this.recordId);
        console.log('user Id==>',this.userId);
        this.getProduct();
    }
    allPicklist;
    @wire(getPicklistValuesByRecordType, {
        objectApiName: Subscription_Line_Item,
        recordTypeId: '012000000000000AAA'
    })
    wiredValues({ error, data }) {
        if (data) {
            this.allPicklist = data.picklistFieldValues;
            if(data.picklistFieldValues && data.picklistFieldValues[Billing_Frequency.fieldApiName]){
                this.billingOptions = JSON.parse(JSON.stringify(data.picklistFieldValues[Billing_Frequency.fieldApiName]));
            }
            
            console.log('OUTPUT : ',JSON.parse(JSON.stringify(data.picklistFieldValues)));
            this.error = undefined;
        } else {
            this.error = error;
        }
    }
    getProduct()
    {
        this.spinner = true;
        getproductList({ productName: this.searchValue, category: this.category, term: this.term, accId: this.recordId, addOn: this.addOn, segment: this.segment})
          .then(result => {
             this.spinner = false;
             console.log('length==>',result.length);
             result.forEach(item =>{
               
                    if(item.termDuration == 'P1M')
                    {
                        item.listPrice =' /mth';
                    }
                    else if(item.termDuration == 'P1Y')
                    {
                        item.listPrice =' /yr';
                    }
                    else if(item.termDuration == 'P3Y')
                    {
                        item.listPrice = ' /tr';
                    }
                   
                
             });
             this.products = result;
            
            //console.log('products==>', JSON.parse(JSON.stringify(result)));
            console.log('products2==>', JSON.stringify(this.products));
            //this.products = JSON.parse(JSON.stringify(result));
            
            if(this.prodLst.length>0)
            {
                this.products.forEach(item=>{
                    item.checked=this.prodLst.some(function(elo) {return elo.productId === item.productId;});
                })
            }
            this.showList=true;
            console.log('length==>',this.products.length);
          })
          .catch(error => {
            this.spinner = false;
            console.error('Error:', error);
        });
    }

    handleInputChange(event)
    {
        //this.prodLst =[]; 
        //this.isNextDisbl = true;
        console.log('toggle==>'+event.target.name);
        if(event.target.name == 'search')
        {
            this.searchValue = event.target.value;
        }
        if(event.currentTarget.name == 'category')
        {
            this.category = event.currentTarget.value;
            if(event.currentTarget.value==='OnlineService')
            {
                this.segmentDsbl = true;
            }
            else
            {
                this.segmentDsbl = false;
            }  
        }
        if(event.currentTarget.name == 'term')
        {
            this.term = event.currentTarget.value;
        }
        if(event.currentTarget.name == 'addOn')
        {
            this.addOn = event.currentTarget.checked;
        }
        if(event.currentTarget.name == 'segment')
        {
            this.segment = event.currentTarget.value;
            console.log('segment: '+this.segment);
        }
        console.log('toggle==>'+this.addOn);
        this.getProduct();
    }
  
    handleNext()
    {
        this.isHeader = false;
        this.isAddProductHeader = false;
        console.log('OUTPUT prodLst: ',JSON.stringify(this.prodLst));
        this.firstSection = 'slds-m-around_medium slds-hide';
        this.secondSection = 'slds-m-around_medium slds-show';
    }

    handlePrevious(event)
    {
        
        this.isHeader = true;
        this.isAddProductHeader = true;
        this.firstSection = 'slds-m-around_medium slds-show';
        this.secondSection = 'slds-m-around_medium slds-hide';
        this.showList=true;
    } 

    closeModal() 
    {
        //Add your code to call apex method or do some processing
        const crossicon = new CustomEvent("crosscliked", {
            detail : false
          });
          // Dispatches the event.
          this.dispatchEvent(crossicon);
    }

    handleBillingCycle(event)
    {
        const productId = event.currentTarget.dataset.id;
        const billingFreq = event.currentTarget.value;
        let index=this.prodLst.findIndex(item => item.productId == productId);
        this.prodLst[index].billingFrq=billingFreq;     
    }
    handleAddProduct(event)
    {
        //var pdtl = event.currentTarget.dataset.dtl;
        var productId = event.currentTarget.value; 
        console.log('before= '+productId);    
        console.log('before= '+event.target.checked);    
        let indx = this.products.findIndex(item => item.productId == productId); 
        this.products[indx].checked=event.target.checked;
        if(event.target.checked)
        {
            console.log('before1 = '+event.target.checked);    
            let index = this.products.findIndex(item => item.productId == productId); 
            console.log('before1 = '+index);  
            var item=this.products[index];
            item.totalPrice=parseInt(item.minimum_Quantity)*item.unitPrice;
            item.quantity=parseInt(item.minimum_Quantity);
            console.log('before1 = '+JSON.stringify(item));  
            this.prodLst.push(item);
            console.log('test data= '+JSON.stringify(this.prodLst)); 
        }
        else
        {
            let index = this.prodLst.findIndex(item => item.productId == productId); 
            if(index>=0)
            {
                this.prodLst.splice(index, 1);
            }            
        }
        console.log('test data= '+JSON.stringify(this.prodLst));
        if(this.prodLst.length>0)
        {
            this.isNextDisbl = false;
        }
        else
        {
            this.isNextDisbl = true;
        }

        // console.log('checked= '+event.currentTarget.checked);
        // console.log('test data='+JSON.stringify(item));
        // console.log('test datan id='+productId);
    }
    handleQuantity(event)
    {
        console.log('try data= '+JSON.stringify(this.prodLst));
        const productId = event.currentTarget.dataset.id;
        const quantity = event.currentTarget.value;
       let index=this.prodLst.findIndex(item => item.productId == productId);
       let totalval=parseInt(quantity)*this.prodLst[index].unitPrice;
       this.prodLst[index].quantity=quantity;
       this.prodLst[index].totalPrice=totalval;        
    }

    handleProducts(modal)
    {
        let index=this.prodLst.findIndex(item => item.productId == modal.productId);
            
        const templist = this.prodLst.map((item) => ({ ...item }));
        templist[index].addQty = modal.quantity;
        templist[index].qtyErrorMsg = modal.flag;
        templist[index].quantity  = templist[index].addQty;
        templist[index].totalPrice =  templist[index].unitPrice * templist[index].addQty;
        templist[index].isChanged = true;
        console.log('updated quantity ==>',templist[index].quantity);
        
        this.prodLst = templist;
        this.prodLst = this.prodLst
        .filter(item => item.isChanged === true) // Filter items based on the condition
        .map((item) => ({ ...item }));

        console.log('after updated billing===>>>'+JSON.stringify(this.prodLst));

        //Add quantity and flag in the products list also.
        let indexProd = this.products.findIndex(item => item.productId == modal.productId);
        const templist1 = this.products.map((item) => ({ ...item }));
        templist1[indexProd].addQty = modal.quantity;
        templist1[index].qtyErrorMsg = modal.flag;
        console.log('quantity',templist1[indexProd].quantity);
        templist1[indexProd].quantity = templist1[indexProd].addQty;
        templist1[indexProd].totalPrice =  templist1[indexProd].unitPrice * templist1[indexProd].addQty;
        templist1[indexProd].isChanged = true;
        
        this.products = templist1; 
    }

    addAction(event)
     {
        const productId = event.target.dataset.id;
        console.log('productId'+productId);
        console.log('Products===>>>'+this.products);
        let index = this.products.findIndex(item => item.productId == productId);
  
        
        const templist = this.products.map((item) => ({ ...item }));
        templist[index].addQty++;
        templist[index].qtyErrorMsg = false;
        templist[index].quantity = templist[index].addQty;
        templist[index].totalPrice =  templist[index].unitPrice * templist[index].addQty;
        //templist[index].billingFrq = templist[index].termDuration == 'P1M'? 'Monthly': 'Monthly';
        templist[index].isChanged = true;
        
        this.products = templist;

        if( templist[index].addQty >0)
        {
        console.log('Add Qty', templist[index].addQty);
        this.isNextDisbl = false;
        this.prodLst = this.products
        .filter(item => item.isChanged === true && item.addQty>0) // Filter items based on the condition
        .map((item) => ({ ...item }));
        }
        console.log('templist===>>>'+JSON.stringify(templist));

       

        console.log('ttttttt===>>>'+JSON.stringify(this.prodLst));
    }

    minusAction(event) 
    {
        const productId = event.target.dataset.id;
        let index=this.products.findIndex(item => item.productId == productId);
        // this.products[index].addQty--;
        const templist = this.products.map((item) => ({ ...item }));
        if( templist[index].addQty >0){
            console.log('Before Minus=' , templist[index].addQty);
            templist[index].addQty--;
            templist[index].quantity = templist[index].addQty;            
            templist[index].totalPrice =  templist[index].unitPrice * templist[index].addQty;
            //if(){
            this.products = templist;

            if(templist[index].addQty >0)
            {
                console.log('test 1',JSON.stringify(this.products));
                this.prodLst = this.products
                .filter(item => item.addQty >0 && item.productId == productId) // Filter items based on the condition
                .map((item) => ({ ...item }));

                console.log('after minus prodList==>',JSON.stringify(this.prodLst));

            }
            else if(templist[index].addQty == 0)
            {
                this.isNextDisbl = true;
                let index=this.prodLst.findIndex(item => item.productId == productId);
                const deleteRecord = this.prodLst.splice(index, 1);
                console.log('Deleted Item',deleteRecord);
                console.log('prod list size==',this.prodLst.length);
                console.log('prod list==',JSON.stringify(this.prodLst));
            }
            else
            {
                console.log('test');
                this.isNextDisbl = true;
                this.prodLst =[]; 
                this.prodLst = '';
            }
        } 
        
            for (var key in this.prodLst) {
                console.log('prod list quantity',this.prodLst[key].addQty);
                if(this.prodLst[key].addQty > 0)
                {
                    this.isNextDisbl = false;
                }
            }
        
    }

    deleterecord(event)
    {
        this.showList=false;
        const productId = event.target.dataset.id;
        console.log('productId'+productId);
        let index=this.prodLst.findIndex(item => item.productId == productId);
        this.prodLst.splice(index, 1);
        let indx=this.products.findIndex(item => item.productId == productId);
        this.products[indx].checked=false;
        this.showList=false;
        this.confirmBtnDisble=true;
        if(this.prodLst.length>0)
        {
            this.confirmBtnDisble=false;
        }

    //     console.log('prod list size==',this.prodLst.length);
    //     console.log('prod list==',JSON.stringify(this.prodLst));

    //    // Remove element from the products list.
    //     let indexProd = this.products.findIndex(item => item.productId == productId);
    //     const templist1 = this.products.map((item) => ({ ...item }));
    //     if( templist1[index].addQty >=0)
    //     {
    //         console.log('templist[index].addQty1111' , templist1[index].addQty);
    //         templist1[index].addQty = 0;
    //         //templist1[index].billingFrq = '--None--';
    //         console.log('templist[index].addQty2',templist1[index].addQty)
    //         templist1[indexProd].quantity = templist1[indexProd].addQty;
    //         templist1[indexProd].totalPrice =  templist1[indexProd].unitPrice * templist1[indexProd].addQty;
    //         templist1[indexProd].isChanged = false;
            
    //         this.products = templist1;
    //     }   
    }

    confirmOrder(event)
    {
        this.spinner=true;
        this.confirmBtnDisble = true;
        if(this.validateAction()) 
        {
            this.handleCreateSubscription();
        }   
        else
        {
            this.confirmBtnDisble = false; 
            this.spinner=false;
        }    

    }     
    
    handleCreateSubscription()
    {
        createSubscription({productList: JSON.stringify(this.prodLst), recordId: this.recordId})
        .then((result) => {              
            console.log('Apex response:', result);   
            if(result ==='Success')
            {
              const closeModal = new CustomEvent("modal", {
                  detail : false
                });
                this.dispatchEvent(closeModal);
      
                this.showSuccessToast();
                this.showInfoToast();
                this.spinner=false;
            }
            else
            {
                //let msg = 'Products is not added in your subscription list.';
                this.showErrorToast(result);
                this.confirmBtnDisble = false;
                this.spinner=false;
            }   
          
        })
        .catch((error) => {        
            console.error('Error:', error);
            this.confirmBtnDisble = false;
            this.spinner=false;
            this.showErrorToast(error.body.message);

        });
    }
    showSuccessToast() {
        const event = new ShowToastEvent({
            title: 'Success',
            message: 'Products successfully added in your subscription list.',
            variant: 'success',
            mode: 'dismissable'
        });
        this.dispatchEvent(event);
    }

    showInfoToast()
    {
      const event = new ShowToastEvent({
          title: 'Info',
          message: 'There is a delay of up to 4 hours between the time a subscription is activated and when its activation status is updated on the list of customer\'s subscriptions.',
          variant: 'info',
          mode: 'sticky'
      });
      this.dispatchEvent(event);
   }

    showErrorToast(msg) {
      const evt = new ShowToastEvent({
          title: 'Error',
          message: msg,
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