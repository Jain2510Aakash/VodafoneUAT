import { LightningElement,api,track,wire } from 'lwc';
import getTrialList from '@salesforce/apex/trialDetails.getTrialList';
import insertAction from '@salesforce/apex/trialDetails.saveDetails';
import getRecordType from '@salesforce/apex/trialDetails.getRecordType';
import getTrialsDtlList from '@salesforce/apex/trialDetails.getTrialsDtlList';
import saveTrialsDetails from '@salesforce/apex/trialDetails.saveTrialsDetails';
import deleteRecord from '@salesforce/apex/trialDetails.deleteRecord';
import sendForFeedback from '@salesforce/apex/trialDetails.sendForFeedback';
import getSiteOption from '@salesforce/apex/trialDetails.getSiteOption';

// import baseURL from '@salesforce/label/c.BaseUrl';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';

import COUNTRY_CODE from '@salesforce/schema/Account.BillingCountryCode';
import BILLING_STATE_CODE from '@salesforce/schema/Account.BillingStateCode';
export default class TrialDetail extends NavigationMixin(LightningElement) 
{
    @api recordId;
    @track spinner=false;
    @track showList=false;
    @track showModel=false;
    @track showOption=false;
    @track showICT=false;
    @track showExtend=true;
    @track showViewModel=false;
    @track type='Initial';
    @track actionTxt='ADD TRIAL';
    @track numberOfDays;
    @track trialStartDate;
    @track trialDiscription;
    @track oppRecordType;
    @track trecordId='';
    @track disableAddBtn=true;
    @track isAccess=true;
    @track isExtension=true;
    @track requestDate;
    @track minDate;
    @track accountId;
    @track firstSection='slds-show';
    @track secondSection='slds-hide';
    @track prevShow=false;
    @track nextShow=true;
    @track saveShow=false;
    @track showJobSheet=false;
    //array
    @track trialDetailsList=[];
    @track trialList=[];
    @track trialListDtl=[];
    @track siteOptionList=[];
    _countries = [];
    _countryToStates = {};

    @track selectedCountry;
    @track selectedState;

    @wire(getPicklistValues, {
        recordTypeId: '012000000000000AAA',
        fieldApiName: COUNTRY_CODE
    })
    wiredCountires({ data }) {
        this._countries = data?.values;
    }

    @wire(getPicklistValues, { recordTypeId: '012000000000000AAA', fieldApiName: BILLING_STATE_CODE })
    wiredStates({ data }) {
        if (!data) {
            return;
        }
        const validForNumberToCountry = Object.fromEntries(Object.entries(data.controllerValues).map(([key, value]) => [value, key]));

        this._countryToStates = data.values.reduce((accumulatedStates, state) => {
            const countryIsoCode = validForNumberToCountry[state.validFor[0]];

            return { ...accumulatedStates, [countryIsoCode]: [...(accumulatedStates?.[countryIsoCode] || []), state] };
        }, {});
    }

    get countries() 
    {
        return this._countries;
    }

    get states() 
    {
        return this._countryToStates[this.selectedCountry] || [];
    }

    handleAddressChange(event)
    {
        if(this.selectedCountry!= event.target.country)
        {
            this.selectedCountry=event.target.country;
            // states();
        }
        if(this.selectedState!= event.target.province)
        {
            this.selectedState=event.target.province;
        }
    }
    
    connectedCallback()
    {
        this.spinner=true;
        var defaultcurrent = new Date();
        this.minDate= defaultcurrent.toISOString();
        this.getTrials();
    }
    getRecordTypeDetails()
    {
        getRecordType({recordId:this.recordId})
        .then(res=>{
            console.log('res= '+JSON.stringify(res));
            //this.isAccess=res.isAccess;
            this.isExtension=!res.isExtension;
            this.oppRecordType=res.recordType;
            this.accountId=res.AccountId;
            if(this.oppRecordType==='ICT')
            {
                this.showICT=true;
            }    
            this.disableAddBtn=res.diabledAddBtn;  
            this.requestDate=res.requestDate;
            this.spinner=false;  
        })
        .catch(error=>{
            this.spinner=false;
        })
    }
    
    getTrials()
    {
        getTrialList({recordId:this.recordId})
        .then(res=>{
            if(res.length>0)
            {
                this.showList=true;                
            } 
            res.forEach(item=>{
                item.showFeedbackBtn=false;
                item.showJobSheetBtn=false;
                if(item.Status__c!='Rejected By Customer' && item.Status__c!='Rejected By HOD')
                {
                    this.type='Extension';
                }
                if(item.Status__c==='Trial End')
                {
                    item.showFeedbackBtn=true;
                }
                if(item.RecordType.Name==='ICT')
                {
                    item.showJobSheetBtn=true;
                }
            })
            console.log('res get= '+JSON.stringify(res));
            this.trialList=res;                
            this.getRecordTypeDetails();       
        })
        .catch(error=>{
            this.spinner=false;
        })
    }

    openTrialModel()
    {
        if(this.isAccess)
        {
            this.showModel=true;
            this.trecordId='';
            this.getSiteOption();
        }
        else
        {
            this.showToast('Access','You do not have sufficient access','error');
        }

    }
    closeModel()
    {
        this.showModel=false;
        this.showViewModel=false;
        this.trecordId='';
        this.trialDetailsList=[];
        //this.trialList=[];
        this.trialListDtl=[];
        this.prevAction();
        this.siteOptionList=[];
        this.showJobSheet=false;
    }
    openDetailLayout(event)
    {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: event.target.dataset.trasId,
                objectApiName: 'Trial__c',
                actionName: 'view'
            },
        });
    }
    nextAction()
    {
        if(this.handle_Check_Validation())
        {
            this.prevShow=true;
            this.nextShow=false;
            this.saveShow=true;
            this.firstSection='slds-hide';
            this.secondSection='slds-show';
        }
    }
    prevAction()
    {
        this.prevShow=false;
        this.nextShow=true;
        this.saveShow=false;
        this.firstSection='slds-show';
        this.secondSection='slds-hide';
    }
    handle_Check_Validation() 
    {
        console.log('true or false');
        var flag=true;
        const allValid = [...this.template.querySelectorAll('lightning-input-field[data-atr="req"]')]
        .reduce((validSoFar, element) => {
            let invVal=true;
            invVal=element.reportValidity();            
            return validSoFar && invVal;
        }, true);
        flag=allValid;
        const allValid1 = [...this.template.querySelectorAll('lightning-input[data-atr="req"]')]
        .reduce((validSoFar, element) => {
            let invVal=true;
            invVal=element.reportValidity();            
            return validSoFar && invVal;
        }, true);
        if(flag)
        flag=allValid1;
        if(this.showExtend)
        {
            const address = this.template.querySelector('lightning-input-address');
            if (!address.city) {
                address.setCustomValidityForField("Complete this field.", "city");
                flag=false;
            } 
            if(!address.street)
            {
                address.setCustomValidityForField("Complete this field.", "street"); //Reset previously set message
                flag=false;
            }
            if(!address.postalCode)
            {
                address.setCustomValidityForField("Complete this field.", "postalCode"); //Reset previously set message
                flag=false;
            }
            address.reportValidity();
            const cmb = [...this.template.querySelectorAll('lightning-combobox')]
            .reduce((validSoFar, element) => {
                console.log('field Name= '+element.fieldName);
                let invVal=true;

                invVal=element.reportValidity();
                console.log('check1= '+element.reportValidity());
                return validSoFar && invVal;
            }, true);
            if(flag)
            {
                flag=cmb;
            }                    
        }
        return flag;
    }
    trialFieldValue(event)
    {
        if (event.target.fieldName == 'Number_of_days__c') 
        {
            this.numberOfDays = event.target.value;
        }
        else if (event.target.fieldName == 'Start_Date__c') 
        {
            this.trialStartDate = event.target.value;
        }
        else if (event.target.fieldName == 'Service_Description__c') 
        {
            this.trialDiscription = event.target.value;
        }
        else if(event.target.fieldName == 'Trial_Request_Date__c')
        {
            this.requestDate=event.target.value;
        }
    }
    saveAction()
    {
        this.spinner=true;
        if(this.handle_Check_Validation())
        {
            if(this.showExtend)
            {
                const address = this.template.querySelector('lightning-input-address');
                const fields={Number_of_days__c:parseInt(this.numberOfDays),Start_Date__c:this.trialStartDate,Service_Description__c:this.trialDiscription,Opportunity__c:this.recordId,Site_location__City__s:address.city,
                Site_location__Street__s:address.street,Site_location__PostalCode__s:address.postalCode,Site_location__StateCode__s:address.province,Site_location__CountryCode__s:address.country,Trial_Type__c:this.type,Trial_Request_Date__c:this.requestDate};
                console.log('data='+JSON.stringify(fields));
                this.recordSave(fields);
            }
            else
            {
                const fields={Number_of_days__c:parseInt(this.numberOfDays),Start_Date__c:this.trialStartDate,Opportunity__c:this.recordId,Trial_Type__c:this.type,Trial_Request_Date__c:this.requestDate,Trial__c:this.trecordId,Extension_Available__c:false};
                console.log('data='+JSON.stringify(fields));
                this.recordSave(fields);
            }
        }
        else
        {
            console.log('validation= ');
            this.spinner=false;
        }
    }
    recordSave(fields)
    {
        insertAction({trialObj:JSON.stringify(fields),trialsList:JSON.stringify(this.trialDetailsList)})
        .then(res=>{
            console.log('result= '+res);
            this.showToast('Save Record','Record has been successfully created...!','success');
            this.closeModel();
            this.getTrials();
            this.spinner=false;
        })
        .catch(error=>{
            console.log('error= '+JSON.stringify(error));
            this.spinner=false;
        })
    }
    addOptions()
    {
        let ind=1;  
        let  slotObj = {Id:null,Name:'',Mobile_Number__c:'',User_Name__c:'',Sim_Serial__c:'',Sub_Category__c:'',Quantity__c:0,Description__c:'',Site_Location__c:'',Account__c:null,Product__c:null};
        this.trialDetailsList.push(slotObj); 
        this.showOption=true;
    }
    deleteOption(event)
    {        
        if(this.trialDetailsList.length>1)
        {
            this.showOption=false;
            let index = event.target.dataset.id;
            let data=this.trialDetailsList;
            data.splice(index, 1);  
            this.trialDetailsList=data;
            data.forEach((ele,ind)=>{
                ele.ind=ind+1;
            })
            if(this.trialDetailsList.length>0)
            {
                this.showOption=true;
            }
        }       
    }
    handleChange(event)
    {
        let index = event.target.dataset.id;
        let value = event.target.value;        
        if (event.target.fieldName == 'Name') 
        {
            this.trialDetailsList[index].Name = value; 
        }
        else if (event.target.fieldName == 'Mobile_Number__c') 
        {
            this.trialDetailsList[index].Mobile_Number__c = value; 
        }
        else if (event.target.fieldName == 'User_Name__c') 
        {
            this.trialDetailsList[index].User_Name__c = value; 
        }
        else if (event.target.fieldName == 'Sim_Serial__c') 
        {
            this.trialDetailsList[index].Sim_Serial__c = value; 
        } 
        else if (event.target.fieldName == 'Sub_Category__c') 
        {
            this.trialDetailsList[index].Sub_Category__c = value; 
        }     
        else if (event.target.fieldName == 'Quantity__c') 
        {
            this.trialDetailsList[index].Quantity__c = parseInt(value); 
        }     
        else if (event.target.fieldName == 'Description__c') 
        {
            this.trialDetailsList[index].Description__c = value; 
        }  
        else if (event.target.fieldName == 'Site_Location__c') 
        {
            this.trialDetailsList[index].Site_Location__c = value; 
        }
        else if (event.target.fieldName == 'Account__c') 
        {
            this.trialDetailsList[index].Account__c = value; 
        }                
    }
    handleServiceChange(event)
    {
        let index = event.target.dataset.id;
        let value = event.target.value;  
        this.trialDetailsList[index].Sub_Category__c = value; 
    }

    get getServiceOption()
    {
        if(this.oppRecordType==='ICT')
        {
            return[            
                { label: 'Microsoft 365 Online Service', value: 'Microsoft 365 Online Service' },
                { label: 'IAAS', value: 'IAAS' },
                { label: 'DRaaS', value: 'DRaaS' },
                { label: 'FWaaS', value: 'FWaaS' },
                { label: 'Managed Wifi', value: 'Managed Wifi' },
                { label: 'DIA', value: 'DIA' },
                { label: 'hPBX', value: 'hPBX' }
            ]
        }
        else if(this.oppRecordType==='Mobile')
        {
            return[            
                { label: 'Broadband', value: 'Broadband' },
                { label: 'Telemetry', value: 'Telemetry' },
                { label: 'Voice and Data', value: 'Voice and Data' },
                { label: 'Voice only', value: 'Voice only' }
            ]
        }
        else
        {
            return[            
                { label: 'Toll Free', value: 'Toll Free' },
                { label: 'Bulk SMS', value: 'Bulk SMS' }
            ]
        }

    }

    viewAction(event)
    {
        this.spinner=true;
        this.showViewModel=true;
        this.trecordId=event.target.value;
        this.getSiteOption();
        console.log('this.closeModel();= '+this.trecordId);
        this.getTrialsDtlList();
    }
    getTrialsDtlList()
    {
        this.spinner=true;
        getTrialsDtlList({recordId:this.trecordId})
        .then(res=>{
            res.forEach(item=>{
                    if(item.Product__c)
                    {
                        item.PName=item.Product__r.Name;
                    }      
                    else
                    {
                        item.PName='';
                    }
                }          
            )
            this.trialListDtl=res;            
            console.log('trialListDtl= '+JSON.stringify(res));
            this.spinner=false;
            this.showOption=true;
        })
        .catch(error=>{
            this.spinner=false;
            console.log('error= '+JSON.stringify(error));
        })
    }
    handleChangeAdd(event)
    {
        let index = event.target.dataset.id;
        let value = event.target.value;        
        if (event.target.fieldName == 'Name') 
        {
            this.trialListDtl[index].Name = value; 
        }
        else if (event.target.fieldName == 'Mobile_Number__c') 
        {
            this.trialListDtl[index].Mobile_Number__c = value; 
        }
        else if (event.target.fieldName == 'User_Name__c') 
        {
            this.trialListDtl[index].User_Name__c = value; 
        }
        else if (event.target.fieldName == 'Sim_Serial__c') 
        {
            this.trialListDtl[index].Sim_Serial__c = value; 
        } 
        else if (event.target.fieldName == 'Sub_Category__c') 
        {
            this.trialListDtl[index].Sub_Category__c = value; 
        }     
        else if (event.target.fieldName == 'Quantity__c') 
        {
            this.trialListDtl[index].Quantity__c = parseInt(value); 
        }     
        else if (event.target.fieldName == 'Description__c') 
        {
            this.trialListDtl[index].Description__c = value; 
        }  
        else if (event.target.fieldName == 'Site_Location__c') 
        {
            this.trialListDtl[index].Site_Location__c = value; 
        }      
        else if (event.target.fieldName == 'Account__c') 
        {
            this.trialListDtl[index].Account__c = value; 
        }       
    }
    handleServiceChangeAdd(event)
    {
        let index = event.target.dataset.id;
        let value = event.target.value;  
        this.trialListDtl[index].Sub_Category__c = value; 
    }
    addOptionsAdd()
    {
        let  slotObj = {Id:null,Name:'',Mobile_Number__c:'',User_Name__c:'',Sim_Serial__c:'',Sub_Category__c:'',Quantity__c:0,Description__c:'',Site_Location__c:'',Account__c:null,Product__c:null,Trial__c:this.trecordId,Service_Type__c:this.oppRecordType,PName:''};
        this.trialListDtl.push(slotObj); 
    }
    saveActionAdd()
    {
        this.spinner=true;
        console.log('trialListDtl= '+JSON.stringify(this.trialListDtl));
        if(this.handle_Check_ValidationAdd())
        {
            saveTrialsDetails({trialsList:JSON.stringify(this.trialListDtl)})
            .then(res=>{
                this.spinner=false;
                this.showToast('Save Record','Record has been successfully created...!','success');
                this.closeModel();
            })
            .catch(error=>{
                this.spinner=false;
                console.log('trials error= '+JSON.stringify(error));
            })
        }
        else
        {
            console.log('false validation');
        }
    }
    handle_Check_ValidationAdd() 
    {
        var flag=true;
        const allValid = [...this.template.querySelectorAll('lightning-input-field[data-atr="req"]')]
        .reduce((validSoFar, element) => {
            console.log('field Name= '+element.fieldName);
            let invVal=true;

            invVal=element.reportValidity();
            console.log('check1= '+element.reportValidity());
            return validSoFar && invVal;
        }, true);
        flag=allValid;
        const cmb = [...this.template.querySelectorAll('lightning-combobox')]
        .reduce((validSoFar, element) => {
            let invVal=true;
            invVal=element.reportValidity();
            return validSoFar && invVal;
        }, true);
        if(flag)
        {
            flag=cmb;
        }                    
        return flag;
    }
    deleteOptionAdd(event)
    {        
        if(this.trialListDtl.length>1)
        {
            let index = event.target.dataset.id;
            let value = event.target.dataset.value;
            let data=this.trialListDtl;
            data.splice(index, 1);  
            this.trialListDtl=data;
            if(value)
            {
                this.deleteOptions(value);
            }
        }       
    }
    deleteOptions(recordId)
    {
        const fields={Id:recordId};
        deleteRecord({trialsObj:JSON.stringify(fields)})
        .then(ers=>{
            //this.showToast('Delete Record','Record has been successfully deleted...!','success');
        })
        .catch(error=>{
            console.log('delete error= '+JSON.stringify(error));
        })
    }

        //Case  Section End 
    showToast(title,msg,errtype) 
    {
        const event = new ShowToastEvent({
            title: title,
            message:msg,
            variant:errtype
        });
        this.dispatchEvent(event);
    }
 
    onAccountSelection(event)
    {  
        const selectedName = event.detail.selectedValue;  
        const selectedId = event.detail.selectedRecordId;  
        const currentIndex=event.detail.currentIndex;
        console.log('accountname= '+selectedName);
        console.log('accountname= '+selectedId);  
        console.log('currentIndex= '+currentIndex);
        if(this.showViewModel)
        {
            this.trialListDtl[currentIndex].Product__c=selectedId;
        }
        else
        {
            this.trialDetailsList[currentIndex].Product__c=selectedId;
        }
  
        console.log('list of product= '+JSON.stringify(this.trialDetailsList));
    }    
     
    extendAction(event)
    {
        if(!this.isExtension)
        {
            this.prevShow=false;
            this.nextShow=false;
            this.saveShow=true;
            this.showModel=true;
            this.trecordId='';      
            this.showModel=true;
            this.showExtend=false;
            this.trecordId=event.target.value;
            this.numberOfDays=event.target.dataset.numberday;
            this.trialStartDate=event.target.dataset.startdate;
            this.requestDate='';
            console.log('numberOfDays= '+this.numberOfDays+' trialStartDate '+this.trialStartDate);
        }
        else
        {
            this.showToast('Access','You do not have sufficient access','error');
        }
    }       
    
    sendForFeedback(event)
    {
        sendForFeedback({recordId:event.target.value})
        .then(res=>{
            this.showToast('Success','Email has been sent successfully','success');
        })
        .catch(error=>{
            console.log('email error= '+JSON.stringify(error))
        })
    }

    @track showSiteModel=false;;
    addSite()
    {
        this.showSiteModel=true;
    }
    getSiteOption()
    {
        getSiteOption({accountId:this.accountId})
        .then(res=>{
            let data=[];
            data.push({ value:'', label: '--None--'});   
            res.forEach(ele=>{
                data.push({value:ele.Id,label:ele.Name});
            })
            this.siteOptionList=data;
        })
        .catch(error=>{
            console.log('site account error= '+JSON.stringify(error));
        })
    }

    showJobSheetAction(event)
    {
        this.trecordId=event.target.value;
        this.showJobSheet=true;
    }
    
}