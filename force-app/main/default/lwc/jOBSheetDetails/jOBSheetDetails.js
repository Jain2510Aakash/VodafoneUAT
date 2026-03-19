import { LightningElement,api,track,wire } from 'lwc';
import getPersonalDetails from '@salesforce/apex/JOBSheetDetails.getPersonalDetails';
import saveRecord from '@salesforce/apex/JOBSheetDetails.saveRecord';
import getStatusOption from '@salesforce/apex/JOBSheetDetails.getAssetOption';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class JOBSheetDetails extends LightningElement 
{
    @api recordId;
    @api ownerType;
    //Boolean
    @track spinner=false;
    @track personalDtl;
    @track todayDate;
    @track conRecordTypeId;
    @track showDtl=false;
    @track trialDtlList=[];
    @track equipmentList=[];
    @track siteOptionList=[];
    @track siteContactList=[];
    @track txtServiceDesc;
    @track txtOther_Notes__c;
    @track txtComments__c;
    @track statusOptionsList=[];
    @track opportunityId;
    @track customerAccountId;
    @track isGuestUser=true;
    @track showJobSheetAs=false;
    @track deleteableList=[];
    @track showSubmitBtn=true;

    connectedCallback()
    {
        this.getPersonalDetails();
        this.getStatusOption();
        if(this.ownerType==='Account Manager')
        {
            this.isGuestUser=false;
            this.showJobSheetAs=true;
        }
    }
    getPersonalDetails()
    {
        this.spinner=true;
        getPersonalDetails({recordId:this.recordId})
        .then(res=>{
            console.log('this datat= '+JSON.stringify(res));
            this.todayDate=res.todayDate;
            this.personalDtl=res.trialObj;
            this.trialDtlList=res.trlDtlList;
            this.txtServiceDesc=res.trialObj.Service_Description__c;
            this.txtOther_Notes__c=res.trialObj.Other_Notes__c;
            this.txtComments__c=res.trialObj.Comments__c;
            this.conRecordTypeId=res.recordTypeId;
            this.equipmentList=res.assetList;
            this.opportunityId=this.personalDtl.Opportunity__c;
            this.customerAccountId=this.personalDtl.Opportunity__r.AccountId;
            let data=[];
            data.push({ value:'', label: '--None--'});   
            this.trialDtlList.forEach(ele=>{
                console.log('data='+JSON.stringify(data));
                let flag=data.some(function(item) {return item.value==ele.Account__c;});
                console.log('flaag= '+flag);
                if(!flag)
                {
                    data.push({value:ele.Account__c,label:ele.Account__r.Name});
                }                
            })
            this.siteOptionList=data;
            if(this.personalDtl.Status__c==='Job Sheet Completed')
            {
                this.showSubmitBtn=false;
                this.showToast('Info','You can only view, cannot change anything as the job sheet is completed.','info','sticky');
            }
            this.showDtl=true;
            this.spinner=false;
        })
        .catch(error=>{
            console.log('getPersonalDetails error= '+JSON.stringify(error));
            this.spinner=false;
        })
    }

    addEquipment()
    {
        let varData={Id:null,Name:'',AccountId:null,Trial__c:this.recordId,Quantity:1,SerialNumber:'',Status:'At Warehouse',Customer_Account__c:this.customerAccountId,Opportunity__c:this.opportunityId};
        this.equipmentList.push(varData);
    }
    deleteOption(event)
    {
        let index = event.target.dataset.id;
        let data=this.equipmentList;
        data.splice(index, 1);  
        this.equipmentList=data;
        if(event.target.dataset.recordid)
        {
            this.deleteableList.push({Id:event.target.dataset.recordid});
        }
        console.log("deleteableList= "+this.deleteableList);
    }
    changeActionNotes(event)
    {
        this.txtOther_Notes__c=event.detail.value;
        console.log('cahnge= '+event.detail.value);
        console.log('Other_Notes__c= '+this.txtOther_Notes__c);
        console.log('Comments__c= '+this.txtComments__c);
    }
    changeActionComments(event)
    {
        this.txtComments__c=event.detail.value;
    }

    contactChange(event)
    {
        let field = event.target.dataset.field;
        let value = event.target.value;
        let dValue = event.target.dataset.value;    
        let dId = event.target.dataset.id;   
        if(this.siteContactList.length>0)
        {
            let ind = this.siteContactList.findIndex(item => item.Trial_Ref_Id__c === dId);
            if(ind>=0)
            {
                let contactfield=this.siteContactList[ind];
                contactfield[field]=value; 
                this.siteContactList[ind]=contactfield;
            }
            else
            {
                let contactfield={
                    AccountId:null,
                    FirstName:'',
                    LastName:'',
                    Email:'',
                    Phone:'',
                    Trial_Ref_Id__c:null,
                    RecorsTypeId:this.conRecordTypeId
                };
                contactfield[field]=value;
                contactfield.AccountId=dValue;
                contactfield.Trial_Ref_Id__c=dId;
                this.siteContactList.push(contactfield);
            }
        }
        else
        {
            let contactfield={
                AccountId:null,
                FirstName:'',
                LastName:'',
                Email:'',
                Phone:'',
                Trial_Ref_Id__c:null,
                RecorsTypeId:this.conRecordTypeId
            };
            contactfield[field]=value;
            contactfield.AccountId=dValue;
            contactfield.Trial_Ref_Id__c=dId;
            this.siteContactList.push(contactfield);
        }

        console.log('contactChange= '+JSON.stringify(this.siteContactList));
    }
    siteStatusChange(event)
    {
        let field = event.target.dataset.field;
        let value = event.target.value;
        let dValue = event.target.dataset.value;    
        let dId = event.target.dataset.id;   
        let ind = this.trialDtlList.findIndex(item => item.Id === dId);
        let stieList=this.trialDtlList[ind];
        stieList[field]=value; 
        this.trialDtlList[ind]=stieList;
    }
    equipmentChange(event)
    {
        let index = event.target.dataset.id;
        let field = event.target.dataset.field;
        let value = event.target.value;
        console.log('before= '+JSON.stringify(this.equipmentList));
        let data=this.equipmentList[index];
        console.log('contactChange= '+field+' '+value+' '+index);
        data[field]=value;
        this.equipmentList[index]=data;
        console.log('after= '+JSON.stringify(this.equipmentList));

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
    saveAction()
    {
        this.spinner=true;
        if(this.validateAction())
        {
            this.saverecord();
        }
        else
        {
            this.spinner=false;
        }
    }
    saverecord()
    {
        console.log("trial list data= "+JSON.stringify(this.equipmentList));
        const field={Id:this.recordId,Other_Notes__c:this.txtOther_Notes__c,Comments__c:this.txtComments__c};
        saveRecord({assestList:JSON.stringify(this.equipmentList),contactList:this.siteContactList,trialObj:JSON.stringify(field),trlDtlList:JSON.stringify(this.trialDtlList),deleteableList:JSON.stringify(this.deleteableList)})
        .then(res=>{
            this.showToast('Success','Job Sheet Save Successfully...!','Success','dismissible');
            this.getPersonalDetails();
            this.closeModel();
            this.spinner=false;
        })
        .catch(error=>{
            this.showToast('erroor',JSON.stringify(error),'error','dismissible');
            this.spinner=false;
        })
    }

    showToast(title,msg,errtype,mode) 
    {
        const event = new ShowToastEvent({
            title: title,
            message:msg,
            variant:errtype,
            mode:mode
        });
        this.dispatchEvent(event);
    }

    get siteStatusOptions()
    {
        return [
            { label: 'Pending', value: 'Pending' },
            { label: 'In Progress', value: 'In Progress' },
            { label: 'Installment Done', value: 'Installment Done' },
        ];
    }
    getStatusOption()
    {
        getStatusOption()
        .then(res=>{
            this.statusOptionsList=res;
            console.log('Status Options= '+JSON.stringify(res));
        })
        .catch(error=>{
            console.log('Status Options List Error= '+JSON.stringify(error));
        })
    }

    closeModel()
    {
        this.showJobSheetAs=false;
        const closeModal = new CustomEvent("modal", {
            detail : false
          });
          this.dispatchEvent(closeModal);
    }
}