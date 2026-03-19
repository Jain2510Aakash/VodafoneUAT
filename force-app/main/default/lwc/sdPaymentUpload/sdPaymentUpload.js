import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import uploadFile from '@salesforce/apex/FileUploaderClass.uploadFile';
import checkFileUpload from '@salesforce/apex/FileUploaderClass.checkFileUpload';
import checkFileUploadOrNot from '@salesforce/apex/FileUploaderClass.checkFileUploadOrNot';


export default class sdPaymentUplaod extends LightningElement {
    @api recordId;
    @track fileData;
    @track buttonDisable =true;
    @track fileUpload;

    connectedCallback() {
        checkFileUploadOrNot({recordId: this.recordId}).then(result=>{
                console.log('value'+result);
                this.fileUpload = result;
            }).catch(error=>{
                console.log(JSON.strigify(error));
            });
    }
    
    openfileUpload(event) {
        const file = event.target.files[0];
        let ext  = file.name;
        let ext1 = ext.split('.');
        console.log('myexte',ext1[1]);
        console.log('fileee1', file);
        
        const fileSize = file.size;
        const maxSize = 1024 * 1024 * 2; // 2MB

        if (fileSize < maxSize) {
            this.buttonDisable=false;
            var reader = new FileReader();
            reader.onload = () => {
                var base64 = reader.result.split(',')[1];
                this.fileData = {
                    'filename': 'SD Payment receipt.'+ext1[1],
                    'base64': base64,
                    'recordId': this.recordId
                };
                console.log(this.fileData);
                console.log(this.fileSize);
            };
            reader.readAsDataURL(file);
        } else {
            // Display an error message if the file size exceeds the limit
            this.showToast('Error', 'File size should not more then 2MB', 'error');
        }
    }
    get disableButton(){
    return !(this.options && this.options.data && this.options.data.length);
}

    handleClick() {
        if(this.fileUpload == true){
            const event = new ShowToastEvent({
                    title: 'Security Deposit Upload link Is Expired',
                    message: 'Your Security Deposit Upload link is expired. For more details please contact with vodafone services...',
                    variant: 'error',
                    mode: 'dismissable'
                });
                this.dispatchEvent(event);
            }
        else {
        if (this.fileData) {
            const { base64, filename, recordId } = this.fileData;
             console.log('result1->', base64, filename, recordId);
            uploadFile({ idParent:recordId,base64:base64,filename:filename }).then(result => {
                console.log('result->',result);
                this.fileData = null;
                let title = `${filename} uploaded successfully!!`;
                this.showToast('Success', title, 'success');
            checkFileUpload({recordId: this.recordId}).then(result=>{
                console.log(result);
            }).catch(error=>{
                console.log(JSON.strigify(error));
            });
                console.log('RecordID>>>>'+ recordId);
                this.VodafoneSite();
               this.fileUpload = true;
            });
        } else {
            // Display an error message if no file is selected
            this.showToast('Error', 'Please select a file', 'error');
        }
    }}
        

    showToast(title, message, variant) {
        const toastEvent = new ShowToastEvent({
            title,
            message,
            variant
        });
        this.dispatchEvent(toastEvent);
    }
    VodafoneSite() { 
		window.location="https://vodafone.com.pg/"; 
	}
}