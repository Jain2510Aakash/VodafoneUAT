import { LightningElement,api,track,wire } from 'lwc';
import getSiteLocation from '@salesforce/apex/EquipmentDetail.getSiteLocation';
import getPersonalDetails from '@salesforce/apex/EquipmentDetail.getDetails';
import saveRecord from '@salesforce/apex/EquipmentDetail.saveRecord';
import getStatusOption from '@salesforce/apex/JOBSheetDetails.getAssetOption';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class ICTJobSheetDetails extends LightningElement 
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
    @track siteDetailsList=[];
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
        this.getSiteLocation();
        this.getStatusOption();
        if(this.ownerType==='Account Manager')
        {
            this.isGuestUser=false;
            this.showJobSheetAs=true;
        }
    }
    getSiteLocation()
    {
        this.spinner=true;
        getSiteLocation({recordId:this.recordId})
        .then(res=>{
            console.log('site data= '+JSON.stringify(res));
            let data=[];
            res.forEach(ele=>
            {
                data.push({value:ele.Id,label:ele.Name});
            })
            this.siteOptionList=data;
            this.getPersonalDetails();
        })
        .catch(error=>{
            console.log('site location  error= '+JSON.stringify(error));
            this.spinner=false;
        })
    }
    getPersonalDetails()
    {
        this.spinner=true;
        getPersonalDetails({recordId:this.recordId})
        .then(res=>{
            console.log('personal data= '+JSON.stringify(res));
            this.todayDate=res.todayDate;
            this.personalDtl=res.oppObj;
            this.equipmentList=res.assetList;
            this.siteDetailsList=res.locationList;
            this.siteDetailsList.forEach(item=>{
                item.showAccount=true;
            })
            this.showDtl=true;
            this.spinner=false;
        })
        .catch(error=>{
            console.log('getPersonalDetails123 error= '+JSON.stringify(error));
            this.spinner=false;
        })
    }
    addSite()
    {
        let varData={Id:null,showAccount:false,Name:'',Account__c:null,Contact__c:null,Opportunity__c:null,Status__c:'Pending',Completion_Date__c:null,FirstName:'',LastName:'',Phone:'',Email:''};
        console.log('siteOptionList le= '+this.siteOptionList.length);
        console.log('siteDetailsList le= '+this.siteDetailsList.length);
        if(this.siteOptionList.length>0 && this.siteOptionList.length>this.siteDetailsList.length)
        {
            this.siteDetailsList.push(varData);
        }
        else
        {
            this.showToast('warning','You can not add more item.','warning');
        }
    }
    addEquipment()
    {
        let varData={Id:null,Name:'',AccountId:null,Quantity:1,SerialNumber:'',Status:'At Warehouse',Customer_Account__c:this.personalDtl.AccountId,Opportunity__c:this.recordId};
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
    //not in use
    changeActionNotes(event)
    {
        this.txtOther_Notes__c=event.detail.value;
        console.log('cahnge= '+event.detail.value);
        console.log('Other_Notes__c= '+this.txtOther_Notes__c);
        console.log('Comments__c= '+this.txtComments__c);
    }
    //not in use
    changeActionComments(event)
    {
        this.txtComments__c=event.detail.value;
    }

    siteChange(event)
    {
        let index = event.target.dataset.id;
        let field = event.target.dataset.field;
        let value = event.target.value;
        let ind = this.siteDetailsList.findIndex(item => item.Account__c === value);
        let flag=this.siteDetailsList.some(function(item) {return item.Account__c==value;});
        if(field==='Account__c' && flag && index!=ind)
        {            
            event.target.value='';
        }
        else
        {
            let data=this.siteDetailsList[index];
            data[field]=value;
            this.siteDetailsList[index]=data;
            console.log('after= '+JSON.stringify(this.siteDetailsList));
        }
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
        //const field={Id:this.recordId,Other_Notes__c:this.txtOther_Notes__c,Comments__c:this.txtComments__c};
        let dataList=[];
        let dataSiteList=[];
        this.siteDetailsList.forEach(item=>{
            if(!item.Contact__c)
            {
                let dObj={AccountId:item.Account__c,FirstName:item.FirstName,LastName:item.LastName,Email:item.Email,Phone:item.Phone};
                dataList.push(dObj);
            }   
            let sObj={Id:item.Id,Account__c:item.Account__c,Contact__c:item.Contact__c,Opportunity__c:this.recordId,Status__c:item.Status__c,Completion_Date__c:item.Completion_Date__c};
            dataSiteList.push(sObj);     
        })
        saveRecord({assestList:JSON.stringify(this.equipmentList),deleteableList:JSON.stringify(this.deleteableList),conList:JSON.stringify(dataList),siteList:JSON.stringify(dataSiteList)})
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

    //Not in use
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