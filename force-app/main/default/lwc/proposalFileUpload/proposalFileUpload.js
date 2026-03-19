import { LightningElement,api,track } from 'lwc';
import getAttachments from "@salesforce/apex/uploadFileDetails.getAttachments";
// importing navigation service
import { NavigationMixin } from 'lightning/navigation';
export default class ProposalFileUpload extends NavigationMixin(LightningElement) {
    @api recordId;
    acceptedFormats = ['.pdf'];
    @track filedata;
    @track files=[];
    @track baseUrl;
    @track totalFile=0;
    @track showAddModel=false;
    connectedCallback()
    {
        this.baseUrl='/lightning/r/Praposal_Request__c/'+this.recordId+'/related/AttachedContentDocuments/view';
        console.log('type= '+this.recordId);
        this.getAllFiles();
    }
    getAllFiles() 
    {
        getAttachments({docIds: this.recordId})
        .then(results => {
            console.log('getAttachments result...',results.length);
            this.totalFile=results.length;
            if (results) {
              //let sfdcBaseURL = window.location.origin;
                results.forEach(file => {
                    //let fname = file.doc.ContentDocument.Description;
                    // let rmprfix ="Screen1_";   
                    file.docId=file.doc.ContentDocument.Id;                    
                    let ftitle = file.doc.ContentDocument.Title;                
                    if(ftitle.length > 30)
                    {
                        file.shortTitle = ftitle.substring(0,30)+'...';
                    }
                    else
                    {
                        file.shortTitle = ftitle;
                    }
                     
                    file.Download = '/sfc/servlet.shepherd/document/download/' + file.doc.ContentDocument.Id + '?operationContext=S1';
                    //file.isVerified = (file.ver.Is_Verified__c ? 'Yes' : 'No');
                    //file.userUrl = '/lightning/r/User/' + file.ver.Verified_By__c + '/view';
                    //file.removePrefex = file.doc.ContentDocument.Description;
                    //file.removePrefex = this.remFirst(file.doc.ContentDocument.Description);
                });
            }
        
            this.files = results;
            console.log(this.files);
            //this.isLoading = false;
        })
        .catch(error => {
            window.console.log('getAttachments error...', error);
            this.isLoading = false;
        });
    }

    addFile()
    {
        this.showAddModel=true;
    }
    closeModel()
    {
        this.showAddModel=false; 
    }
    // it will show the preview of the file based on ContentDocumentId
    filePreview(event) 
    {
    // Naviagation Service to the show preview
    this[NavigationMixin.Navigate]({
        type: 'standard__namedPage',
        attributes: {
            pageName: 'filePreview'
        },
        state : {
            // assigning ContentDocumentId to show the preview of file
            selectedRecordId:event.currentTarget.name
        }
        })
}
    handleUploadFinished(event) 
    {     
        this.getAllFiles();
        this.closeModel();
    }
}