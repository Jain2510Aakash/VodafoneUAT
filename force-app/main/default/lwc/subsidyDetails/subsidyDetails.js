import { LightningElement, api, track } from 'lwc';
import getOppLineItem from '@salesforce/apex/SubsidyControler.getOppLineItem';
import getUserDetails from '@salesforce/apex/SubsidyControler.getDetails';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import saveDetail from '@salesforce/apex/SubsidyControler.saveDetail';
import getSubsidyList from '@salesforce/apex/SubsidyControler.getSubsidyList';

import UserId_FIELD from '@salesforce/user/Id';
import UserName_FIELD from '@salesforce/schema/User.Name';
export default class SubsidyDetails extends NavigationMixin(LightningElement) {
    @api recordId;
    @track spinner=false;
    @track showModel=false;
    @track subsidyList=[];
    @track subsidyLineItem=[];
    @track userDetails;
    @track userRole;
    @track termMaxValue;
    @track oppDtl;
    @track depositTerm=0;
    @ track disableBtn=true;
    @track mcsList=[];
    
    connectedCallback()
    {
        this.getUser();
    }

    getUser()
    {
        this.spinner=true;
        getUserDetails({recordId:this.recordId})
        .then(res=>{
            console.log('res datat= '+JSON.stringify(res));
            this.userDetails = res.userDtl;
            this.userRole = res.userDtl.UserRole.Name;
            this.oppDtl=res.opportunityDtl;
            this.mcsList=res.mcs;
            if(this.userDetails.Id == this.oppDtl.OwnerId && this.userRole == 'Account Manager' )
            {
                this.termMaxValue = this.getValue('Account Manager');
                this.disableBtn=false;
            }
            else if (this.userDetails.Id == this.oppDtl.OwnerId && (this.userRole == 'Team Leaders Alpha Team' || this.userRole == 'Team Leaders Closers' || this.userRole == 'Team Leaders Dream Team'))
            {
                this.termMaxValue =this.getValue('Team Leader');
                this.disableBtn=false;
            }
            else if (this.userDetails.Id == this.oppDtl.Team_Lead__c && (this.userRole == 'Team Leaders Alpha Team' || this.userRole == 'Team Leaders Closers' || this.userRole == 'Team Leaders Dream Team'))
            {
                this.termMaxValue = this.getValue('Team Leader');
                this.disableBtn=false;
            }
            else if (this.userDetails.Id == this.oppDtl.Line_Manager__c && this.userRole == 'Business Development Manager')
            {
                this.termMaxValue =this.getValue('Line Manager');
                this.disableBtn=false;
            }
            else if (this.userRole == 'CCO' || this.userRole == 'Head of Corporate')
            {
                this.termMaxValue = this.getValue('Management');
                this.disableBtn=false;
            }
            else
            {
                this.termMaxValue = this.getValue('Other');
            }
            this.getSubsidyList();
            this.spinner=false;
        })
        .catch(error=>{
            this.spinner=false;
            console.log('user list error= '+JSON.stringify(error));
        })
    }

    getValue(type)
    {
        let data=this.mcsList.find((item) => item.Type__c === type); 
        return data.Term__c;
    }
    getSubsidyList()
    {
        getSubsidyList({recordId:this.recordId})
        .then(res=>{
            console.log('json data= '+JSON.stringify(res));
            this.subsidyList=res;
        })
        .catch(error=>{
            console.log('get getSubsidyList error= '+JSON.stringify(error));
        })
    }
    getOppLineItem()
    {
        console.log('userRole : ',this.userRole);        
        console.log(this.termMaxValue);
        getOppLineItem({recordId:this.recordId})
        .then(res=>{
            console.log(JSON.stringify(res));
            if(res.length>0)
            {
                console.log(JSON.stringify(res));
                let data=[];
                res.forEach(item=>{
                    var totalAmt=parseFloat((item.Quantity*parseInt(this.depositTerm)*item.Unit_Price__c).toFixed(2));
                    let val={Id:null,Product__c:item.Product2Id,ProductName:item.Product2.Name,ProductCode:item.ProductCode,Term__c:parseInt(this.depositTerm),Unit_Price__c:item.Unit_Price__c,
                        Quantity__c:item.Quantity,Sub_Total__c:totalAmt};
                    data.push(val);
                })   
                this.subsidyLineItem= data;      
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

    openSubsidyModel()
    {
        this.getOppLineItem();
    }

    closeModel()
    {
        this.showModel=false;
        this.subsidyLineItem=[];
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
            var totalAmt=parseFloat((this.subsidyLineItem[index].Quantity__c*parseInt(value)*this.subsidyLineItem[index].Unit_Price__c).toFixed(2));
            this.subsidyLineItem[index].Term__c=value;
            this.subsidyLineItem[index].Sub_Total__c=totalAmt;
        }
        else
        {
            event.target.value=parseInt(depositTerm);
            var totalAmt=parseFloat((this.subsidyLineItem[index].Quantity__c*parseInt(this.depositTerm)*this.subsidyLineItem[index].Unit_Price__c).toFixed(2));
            this.subsidyLineItem[index].Term__c=parseInt(depositTerm);
            this.subsidyLineItem[index].Sub_Total__c=totalAmt;
        }

    }
    saveAction()
    {
        this.spinner=true;
        if(this.validateAction())
        {
            if(this.subsidyLineItem.length>0)
            {
                this.recordSave();
            }
            else
            {
                this.showToast('error','There is no Product Line Item.','error');
                this.spinner=false;
            }
        }
        else
        {
            this.spinner=false;
        }
    }
    recordSave()
    {
        console.log('entry 1'+JSON.stringify(this.subsidyLineItem));
        let totalAmount=0;
        this.subsidyLineItem.forEach(item=>{
            console.log('entry 11');
            totalAmount=(totalAmount+item.Sub_Total__c);
            console.log('entry 12');
        })
        console.log('entry 2')
        const field={Account__c:this.oppDtl.AccountId,Total_Amount__c:totalAmount,Opportunity__c:this.oppDtl.Id};
        console.log('entry 3'+JSON.stringify(field));
        saveDetail({obj:JSON.stringify(field)})
        .then(res=>{
            this.showToast('Success','Record Save Successfully...!','Success');
            this.closeModel();
            this.getSubsidyList();
            this.spinner=false;
        })
        .catch(error=>{
            console.log('save error= '+JSON.stringify(error));
            this.spinner=false;
        })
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
    openDetailLayout(event)
    {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: event.target.dataset.trasId,
                objectApiName: 'Subsidy__c',
                actionName: 'view'
            },
        });
    }
}