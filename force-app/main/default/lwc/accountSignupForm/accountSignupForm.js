import { LightningElement, api, track, wire } from 'lwc';
import uploadFile from '@salesforce/apex/CustomFileUploadLWCCtrl.uploadFile';
import checkFileUploaded from '@salesforce/apex/CustomFileUploadLWCCtrl.checkFileUploaded';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import { NavigationMixin } from 'lightning/navigation';

export default class AccountSignupForm extends NavigationMixin (LightningElement){

    @track showSpinner = false;
    @track fileData;
    @track isValid = true;
    @api recordId;
    @track isShow=true;
    @track fields = {
        fileName1: '',
        fileName2: '',
        fileName3: '',
        fileName4: '',
        fileName5: '',
        fileName6: '',
        fileName7: '',
        fileName8: '', 
        fileName9: '',
        fileName10: '',
        fileName11: '',
        fileName12:''
    };

    @track UploadFile = 'Upload File';
    @track selectedOption;

    @track individual = false;

    @track business = false;
    @track MAX_FILE_SIZE = 2097152;

    @track allFiles = [];
    // acceptedFormat = '.jpg, .csv, .png, .doc, .pdf';

    get acceptedFormat() {

        return ['.jpg, .csv, .png, .doc, .pdf'];
        console.log(acceptedFormat);
    }

    get getServiceOption()
    {
        return [
            { label: 'Individual', value: 'individual' },
            { label: 'Business', value: 'business' }
        ];
    }
    connectedCallback()
    {
        this.checkFileUploaded();
    }
    checkFileUploaded()
    {
        checkFileUploaded({recordId:this.recordId})
        .then(res=>{
            if(res)
            {
                this.showErrorToast('File already uploaded');
                this.isShow=false;
            }
        })
        .catch(error=>{
            console.log('error in file status= '+JSON.stringify(error));
        })
    }
    changeHandler(event) 
    {
        this.allFiles=[];
        let field = event.target.name;
        console.log('field>' + field);
        if (field === 'optionSelect')
        {
            this.allFiles = [];
            this.selectedOption = event.target.value;            
            if (this.selectedOption == 'individual') 
            {
                this.individual = true;
                this.business = false;
            }
            if (this.selectedOption == 'business') 
            {
                this.individual = false;
                this.business = true;
            }
            //alert("you have selected : "+this.selectedOption);
        }
    }
    // closewindow
    closeAction() 
    {
        this.dispatchEvent(new CloseActionScreenEvent());
    }    

    handleFilesChange(event) 
    {
        this.fields[event.target.dataset.field] = 'Uploaded '+event.target.name;
        this.openfileUpload(event);
       
    }


    openfileUpload(event) 
    {
        console.log('open file upload');
        const file = event.target.files[0];
        var fname = event.target.name;
        const fileSize = file.size;
        console.log('size==>',fileSize);
       
        if (fileSize < this.MAX_FILE_SIZE)
        {
            //this.buttonDisable=false;
            console.log('Under if when size less then 2 mb');
            var reader = new FileReader();
            reader.onload = () => {
                let extn= file.name.split('.').pop();
                var base64 = reader.result.split(',')[1];
                this.fileData = {
                    'filename': fname+'.'+extn,
                    'base64': base64,
                    'recordId': this.recordId
                };
                console.log('file date==>',JSON.stringify(this.fileData));
                //console.log(this.fileSize);
                if(this.allFiles.length>0)
                {
                    let ind=this.allFiles.findIndex(item => item.fileName == fname);
                    console.log('index==>',ind);
                    if(ind>-1)
                    {
                        this.allFiles[ind].fileData=this.fileData;
                    }
                    else
                    {
                        this.allFiles.push({fileName:fname,fileData:this.fileData});
                    }
                }
                else
                {
                    this.allFiles.push({fileName:fname,fileData:this.fileData});
                }
                
                console.log('fileUpdate data==>',JSON.stringify(this.allFiles));
            };
            reader.readAsDataURL(file);
            
            //console.log('fileUpdate data==>',JSON.stringify(this.allFiles));

        } 
        else 
        {
            // Display an error message if the file size exceeds the limit
            //this.showToast('Error', 'File size should not more then 2MB', 'error');
            console.log('size more then 2 mb');
            let message = 'File size should not more then 2MB';
            this.showErrorToast(message);
        }
    }

    checkValidity(fileInputs) 
    {
        let isValid = true;
        for (let i = 0; i < fileInputs.length; i++) 
        {
            const fileInput = fileInputs[i];
            if (fileInput.checkValidity() === false) 
            {
                fileInput.reportValidity();
                isValid = false;
            }
        }
        return isValid;
    }

    handleUpload()
    {
        const fileInputs = this.template.querySelectorAll('lightning-input');
        this.isValid = this.checkValidity(fileInputs);
        if (this.isValid === false) return;

        if (this.allFiles.length == 5) 
        {
           this.handleApexMethod();
        }
        else if(this.allFiles.length == 7)
        {
            this.handleApexMethod();
        }
    }

    handleApexMethod()
    {
        this.showSpinner = true; // Show loading spinner during file upload
        console.log('json data final:= '+JSON.stringify(this.allFiles));
        console.log('json data recordId:= '+this.recordId);
        uploadFile({ idParent: this.recordId, fileData: JSON.stringify(this.allFiles)})
        .then(result => {
            // File uploaded successfully
            this.showSpinner = false;
            this.isShow=false;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'File Uploaded Successfully',
                    variant: 'success',
                }),
            );   
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: 'https://vodafone.com.pg/' // replace with the actual URL
                }
            });
        })
        .catch(error => {
            console.log(JSON.stringify(error));
            this.showSpinner = false; // Hide loading spinner
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error while uploading File 1',
                    message: error.message,
                    variant: 'error',
                }),
            );
        });
    }

    handleSpinner() 
    {
        this.showSpinner = !this.showSpinner;
    }

    showErrorToast(message)
    {
      const evt = new ShowToastEvent({
          title: 'Error',
          message: message,
          variant: 'error',
          mode: 'dismissable'
      });
      this.dispatchEvent(evt);
    }
    updateRecordView() 
    {
        setTimeout(() => {
            eval("$A.get('e.force:refreshView').fire();");
        }, 1000);
    }
}