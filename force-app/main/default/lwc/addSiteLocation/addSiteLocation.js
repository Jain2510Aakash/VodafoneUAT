import { LightningElement,track,api,wire } from 'lwc';
import saveSiteDetails from '@salesforce/apex/SiteLocationDetails.saveSiteDetails';
import getAccountId from '@salesforce/apex/SiteLocationDetails.getAccountId';
import getSiteAccountList from '@salesforce/apex/SiteLocationDetails.getSiteAccountList';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';

import COUNTRY_CODE from '@salesforce/schema/Account.BillingCountryCode';
import BILLING_STATE_CODE from '@salesforce/schema/Account.BillingStateCode';
import { NavigationMixin } from 'lightning/navigation';
export default class AddSiteLocation extends NavigationMixin(LightningElement) 
{
    @api recordId;
    @track selectedCountry;
    @track selectedState;
    @track parentAccountId;
    @track Name;
    @track spinner=false;
    @track showSiteModel=false;
    @track siteAccountList=[];
    _countries = [];
    _countryToStates = {};
    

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
    connectedCallback()
    {
        this.getAcocuntDtl();
    }

    openSiteModel(event)
    {
        this.showSiteModel=true;
    }
    
    closeModel()
    {
        this.showSiteModel=false;
        this.Name='';
    }

    getSiteAccountList()
    {
        console.log('APrent record Id=>',this.parentAccountId)
        getSiteAccountList({recordId:this.parentAccountId})
        .then(res=>{
            this.siteAccountList=res;
            this.siteAccountList.forEach(item=>{
                item.customerName=item.Parent.Name;
            })
            console.log('data==>',JSON.stringify(siteAccountList));
            this.spinner=false;
        })
        .catch(error=>{
            console.log("get error in get site account list= "+JSON.stringify(error));
            this.spinner=false;
        })
    }
    getAcocuntDtl()
    {
        this.spinner=true;
        getAccountId({recordId:this.recordId})
        .then(res=>{
            this.parentAccountId=res;
            this.getSiteAccountList();
        })
        .catch(error=>{
            console.log('get error on get Account= '+JSON.stringify(error));
            this.spinner=false;
        })
    }
    nameChnage(event)
    {
        this.Name=event.target.value;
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
    handle_Check_Validation(event)
    {
        var flag=true;
        const allValid = [...this.template.querySelectorAll('lightning-input-field[data-atr="req"]')]
        .reduce((validSoFar, element) => {
            let invVal=true;
            invVal=element.reportValidity();            
            return validSoFar && invVal;
        }, true);
        flag=allValid;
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
        return flag;
    }

    saveAction()
    {
        this.spinner=true;
        if(this.handle_Check_Validation())
        {
            const address = this.template.querySelector('lightning-input-address');
            const fields={Name:this.Name,ParentId:this.parentAccountId,BillingCity:address.city,BillingStreet:address.street,BillingPostalCode:address.postalCode,BillingStateCode :address.province,BillingCountryCode:address.country};
            console.log('data='+JSON.stringify(fields));
            this.saveSiteDetails(fields);

        }
        else
        {
            console.log('validation= ');
            this.spinner=false;
        }
    }

    saveSiteDetails(fields)
    {
        console.log("data fields= "+JSON.stringify(fields));
        saveSiteDetails({obj:JSON.stringify(fields)})
        .then(res=>{
            this.showToast('Success!','Site Location added successfully','success');
            this.closeModel();
            this.getSiteAccountList();      
        })
        .catch(error=>{
            console.log("save Accoiunt Error= "+JSON.stringify(error));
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
    openDetailLayout(event)
    {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: event.target.dataset.trasId,
                objectApiName: 'Account',
                actionName: 'view'
            },
        }).then(generatedUrl => {
            window.open(generatedUrl,"_blank");
        });;
    }
}