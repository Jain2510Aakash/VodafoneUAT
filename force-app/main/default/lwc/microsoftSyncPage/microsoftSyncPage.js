import { LightningElement, track } from 'lwc';
import runBatch from '@salesforce/apex/MicroSoftBtachExecution.runBtachClasses';
import getJobId from '@salesforce/apex/MicroSoftBtachExecution.getCustomeSettingFieldValue';
import getAccessToken from '@salesforce/apex/MS_PriceBookTokenController.getAccessToken';
import { NavigationMixin } from 'lightning/navigation';
import reDirectURL from '@salesforce/label/c.PriceAccessToken';
export default class MicrosoftSyncPage extends NavigationMixin(LightningElement) {
 @track value='Sync Products';
 @track isBtnDsbl = false;
 @track message = false;
 @track priceListMessage = false;

    syncOptions = [
        { label: 'Sync Software Products', value: 'Sync Software Products' },
        { label: 'Sync Online Services Products', value: 'Sync Online Services Products' },
        { label: 'Sync Pricelist', value: 'Sync Pricelist' },
        { label: 'Sync Customers', value: 'Sync Customers' },
        { label: 'Sync Subscriptions', value: 'Sync Subscriptions' },
    ];

    connectedCallback() {
        getJobId()
          .then(result => {
            console.log('Result', result);
            if(result)
            {
                this.isBtnDsbl = false;
                this.message = false;
            }
            else if(result == false)
            {
                this.isBtnDsbl = true;
                this.message = true;
                console.log('dsable' + Cache.Session.get('disableButton') );
                //this.isBtnDsbl=   Cache.Session.get('disableButton');// this.isBtnDsbl);
            }
          })
          .catch(error => {
            //this.isBtnDsbl = true;
           // this.message = true;
            console.error('Error:', error);
        });
    }

    handleInputChange(event)
    {
        this.value = event.detail.value;
        console.log('value==>',this.value);
    }

    handleSubmit()
    {
        this.isBtnDsbl = true;
       // Cache.Session.put('disableButton', this.isBtnDsbl);
        this.message = true;
        //alert('submit' + this.value);
        if(this.value === 'Sync Pricelist')
        {
            this.priceListMessage = true;
            getAccessToken()
            .then((result) => {
                console.log('====',result);
                if(result =='url'){
                    console.log('=result',result);
                    this[NavigationMixin.GenerateUrl]({
                        attributes: {
                            url: reDirectURL
                            //url: 'https://login.microsoftonline.com/7e50d1da-6c9b-446c-ac8d-2a86d239c213/oauth2/v2.0/authorize?scope=https%3a%2f%2fapi.partner.microsoft.com%2fuser_impersonation+offline_access+openid+profile&response_type=code&client_id=2ab21252-e877-4542-95e0-329d049afde7&redirect_uri=https%3a%2f%2fvodafonepng--devenv--c.sandbox.vf.force.com/apex/MS_GetPriceBookToken&client-request-id=65cb5608-beeb-4cc3-8b15-83bf7af29a6b&x-client-SKU=MSAL.CoreCLR&x-client-Ver=4.8.1.0&prompt=select_account&sso_nonce=AwABAAEAAAACAOz_BQD0_yqOVMS_Esqwa50OXVKkgnKJrVX798ZbZqcHQ-_oR0A1XFBn3VoK0StGlitNwVZNYW3-xzmtfL62YuSn2wVjuhMgAA&mscrid=65cb5608-beeb-4cc3-8b15-83bf7af29a6b&claims=%7B%22access_token%22%3A%7B%22XMS_CC%22%3A+%7B%22values%22%3A%5B%22ProtApp%22%5D%7D%7D%7D'
                            //url: 'https://login.microsoftonline.com/7e50d1da-6c9b-446c-ac8d-2a86d239c213/oauth2/v2.0/authorize?scope=https%3a%2f%2fapi.partner.microsoft.com%2fuser_impersonation+offline_access+openid+profile&response_type=code&client_id=2ab21252-e877-4542-95e0-329d049afde7&redirect_uri=https%3a%2f%2fvodafonepng--uat--c.sandbox.vf.force.com/apex/MS_GetPriceBookToken&client-request-id=65cb5608-beeb-4cc3-8b15-83bf7af29a6b&x-client-SKU=MSAL.CoreCLR&x-client-Ver=4.8.1.0&prompt=select_account&sso_nonce=AwABAAEAAAACAOz_'
                        }
                    }).then(generatedUrl => {
                        console.log('==',generatedUrl);
                        window.open(reDirectURL);                       
                        //window.open('https://login.microsoftonline.com/7e50d1da-6c9b-446c-ac8d-2a86d239c213/oauth2/v2.0/authorize?scope=https%3a%2f%2fapi.partner.microsoft.com%2fuser_impersonation+offline_access+openid+profile&response_type=code&client_id=2ab21252-e877-4542-95e0-329d049afde7&redirect_uri=https%3a%2f%2fvodafonepng--devenv--c.sandbox.vf.force.com/apex/MS_GetPriceBookToken&client-request-id=65cb5608-beeb-4cc3-8b15-83bf7af29a6b&x-client-SKU=MSAL.CoreCLR&x-client-Ver=4.8.1.0&prompt=select_account&sso_nonce=AwABAAEAAAACAOz_BQD0_yqOVMS_Esqwa50OXVKkgnKJrVX798ZbZqcHQ-_oR0A1XFBn3VoK0StGlitNwVZNYW3-xzmtfL62YuSn2wVjuhMgAA&mscrid=65cb5608-beeb-4cc3-8b15-83bf7af29a6b&claims=%7B%22access_token%22%3A%7B%22XMS_CC%22%3A+%7B%22values%22%3A%5B%22ProtApp%22%5D%7D%7D%7D');
                        //window.open('https://login.microsoftonline.com/7e50d1da-6c9b-446c-ac8d-2a86d239c213/oauth2/v2.0/authorize?scope=https%3a%2f%2fapi.partner.microsoft.com%2fuser_impersonation+offline_access+openid+profile&response_type=code&client_id=2ab21252-e877-4542-95e0-329d049afde7&redirect_uri=https%3a%2f%2fvodafonepng--uat--c.sandbox.vf.force.com/apex/MS_GetPriceBookToken&client-request-id=65cb5608-beeb-4cc3-8b15-83bf7af29a6b&x-client-SKU=MSAL.CoreCLR&x-client-Ver=4.8.1.0&prompt=select_account&sso_nonce=AwABAAEAAAACAOz_');
                    });
                }
            })
            .catch((error) => {
                console.log(error);
            });
        }
        else
        {
            runBatch({ batchclass:this.value})
            .then((result) => {
                
                console.log('Apex response:', result);               
            })
            .catch((error) => {
                  console.error('Error:', error);
            });
        }
    }
}