import { LightningElement,api, track } from 'lwc';
import getAssetList from '@salesforce/apex/EquipmentDetail.getAssetList';
export default class EquipmentDetail extends LightningElement 
{ 
    @track spinner=false;
    @api recordId;
    @api ownerType;
    @track showJobSheet=false;
    connectedCallback()
    {
        this.getAssetList();
    }
    getAssetList()
    {
        this.spinner=true;
        getAssetList({recordId:this.recordId})
        .then(res=>{
            this.equipmentList=res;
            this.spinner=false;
        })
        .catch(error=>{
            console.log('get equipment list error= '+JSON.stringify(error));
            this.spinner=false;
        })
    }
    showJobSheetAction(event)
    {
        this.showJobSheet=true;
    }
    closeModel()
    {
        this.showJobSheet=false;
        this.getAssetList();
    }
}