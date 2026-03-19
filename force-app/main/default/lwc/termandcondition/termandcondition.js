import { LightningElement,api,track } from 'lwc';
import getTermAndCondition from '@salesforce/apex/RequestDetailOperation.getTermAndCondition';
export default class Termandcondition extends LightningElement 
{
    @track termList=[];
    connectedCallback()
    {
        this.getTermAndConditionList();
    }

    getTermAndConditionList()
    {
        getTermAndCondition()
        .then(res=>{
            this.termList=res;
        })
        .catch(error=>{
            console.log('error in get Term and Condition= '+JSON.stringify(error));
        })
    }
}