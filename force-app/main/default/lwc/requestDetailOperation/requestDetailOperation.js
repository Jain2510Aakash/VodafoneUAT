import { LightningElement,track,api } from 'lwc';
import getRequestDetailList from '@salesforce/apex/RequestDetailOperation.getRequestDetailList';
import getBasicDetail from '@salesforce/apex/RequestDetailOperation.getBasicDetail';
import uploadFileContent from '@salesforce/apex/RequestDetailOperation.uploadFileContent';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import deleteFile from '@salesforce/apex/RequestDetailOperation.deleteFile';
export default class RequestDetailOperation extends LightningElement 
{
    @api recordId;
    @track requestDtl;
    @track recordTypeName;
    @track docId;
    @track docName;
    @track requestDtlList=[];
    @track downloaddata=[];

    connectedCallback()
    {
        this.getBasicDetail();
    }
    getBasicDetail()
    {
        getBasicDetail({recordId:this.recordId})
        .then(res=>{
            this.requestDtl=res;
            this.recordTypeName=res.RecordType.DeveloperName;
            console.log('badic Detail= '+JSON.stringify(res));
        })
        .catch(error=>{
            console.log('error in get request basic dtl= '+JSON.stringify(error));
        })
    }
    downloadAction()
    {
        this.getRequestdtlList();
    }
    getRequestdtlList()
    {
        getRequestDetailList({recordId:this.recordId})
        .then(res=>{
            if(res.length>0)
            {
                this.requestDtlList=res;                
                console.log('success');
                this.downloaddata=res;
                this.downloadCSVFile();
            }
            else
            {
                console.log('no data');
                this.showToast('Error!','There is no request detail','error');
            }
        })
        .catch(error=>{
            console.log('error in get request dtl list= '+JSON.stringify(error));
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


    downloadCSVFile() 
    {           
        console.log('join 1');
        let rowEnd = '\n';
        let csvString = '';
        // this set elminates the duplicates if have any duplicate keys
        let rowData = new Set();
        // getting keys from data
        this.downloaddata.forEach(function (record) {
            Object.keys(record).forEach(function (key) {
                rowData.add(key);
            });
        });
        console.log('join 2')

        // Array.from() method returns an Array object from any object with a length property or an iterable object.
        rowData = Array.from(rowData);
        let testrow=[];
        let fileName='Default.csv';
        if(this.recordTypeName==='New_Connection')
        {
            let rowData=["Id","Connection_Completed__c","Concealed_ID__c","Connection_Type__c","Credit_Limit_Data__c","Credit_Limit_Voice__c","End_Date__c","IDD__c","MSISDN__c","Notes__c","Postpay_Recharge__c","Postpay_Simcard__c","Prepay_Simcard__c","Product_Name__c","Receipt_No__c","Roaming_Data_g__c","Roaming_Voice__c","Start_Date__c","Static_IP__c","User_Name__c","Prepay_to_PostPay_Porting__c","Business_talks_CUG__c","Broadband_Plan__c","Smart_Plans__c","Voice_Plan__c","VAS_Plan__c","Telemetry_Plan__c"];
            testrow=rowData;
            fileName='MobileVasConnectionDetails.csv';
        }
        else if(this.recordTypeName==='New_Connection_ICT')
        {
            let rowData=["Id","Bandwidth__c","Description_of_Service__c","Revenue_VEP__c","Revenue_VIP__c","Service_Type__c","Site_Name__c","Subscription_Name__c","Number_of_Users__c","Domain_Hosting__c","Channels__c","WAN_Internet_Link_Mbps__c","Number_of_AP_Indoor__C","Number_of_AP_Outdoor__c","Number_of_POE_Switch__c","Rackspace_Unit__c","Tupe_of_Equipments_Device__c","Total_Power_Consumption_watts__c","CPU__c","RAM_GB__c","Storage_GB__c","Internet_On_Server_Mbps__c","Branch__c","Connectivity_Type__c","Attendant_Console__c","Billing_Number__c","Call_Grabber__c","Call_Rates__c","Cloud_Voice__c","DID__c","Hunting_Hunt_Group__c","IVR__c","Meet_me_Conferencing__c","PC_Client__c","Phone_App__c","Phones__c","Plan_Name__c","Support__c","Trunk__c","Video_Collaboration__c"];
            testrow=rowData;
            fileName='ICTConnectionDetails.csv';
        }
        else if(this.recordTypeName==='Acceptance')
        {
            let rowData=["Id","Equipment_Name__c","Equipment_Serial_Number__c","Equipment_Retail_Amount__c","Data_Plan__c"];
            testrow=rowData;
            fileName='AcceptanceDetails.csv';
        }
        else if(this.recordTypeName==='Disconnection')
        {
            let rowData=["Id","MSISDN_Lookup__c","Model__c","Cost__c","Mths_on_contract__c","Pro_rated_Value_VIP__c","Notes__c"];
            testrow=rowData;
            fileName='DisconnectionDetails.csv';
        }
        else if(this.recordTypeName==='Subsidy_Drawdown_Request')
        {
            let rowData=["Id","Equipment_Name__c","Equipment_Serial_Number__c","Equipment_Retail_Amount__c","Data_Plan__c","User_Name__c",'Addendum_Number__c',"Cash_Receipts_Voucher_Number__c"];
            testrow=rowData;
            fileName='Subsidy_Drawdown_Request.csv';
        }
        console.log('join')
        console.log('rowData'+JSON.stringify(rowData));        
        // splitting using ','
        csvString += testrow.join(',');
        csvString += rowEnd;

        // main for loop to get the data based on key value
        for(let i=0; i < this.downloaddata.length; i++)
        {
            let colValue = 0;
            // validating keys in data
            for(let key in testrow) 
            {
                if(testrow.hasOwnProperty(key)) 
                {
                    // Key value 
                    //console.log('key1'+key)
                    // Ex: Id, Name                    
                    let rowKey = testrow[key];                    
                    // add , after every value except the first.
                    if(colValue > 0)
                    {
                        csvString += ',';
                    }                    
                    let value = this.downloaddata[i][rowKey] === undefined ? '' : this.downloaddata[i][rowKey];
                    csvString += '"'+ value +'"';
                    colValue++;
                }                
            }
            csvString += rowEnd;
        }
        // Creating anchor element to download
        let downloadElement = document.createElement('a');
        // This  encodeURI encodes special characters, except: , / ? : @ & = + $ # (Use encodeURIComponent() to encode these characters).
        downloadElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csvString);
        downloadElement.target = '_self';
        // CSV File Name
        downloadElement.download = fileName;
        // below statement is required if you are using firefox browser
        document.body.appendChild(downloadElement);
        // click() Javascript function to download CSV file
        downloadElement.click(); 
    }

    get acceptedFormats() 
    {
        return ['.csv'];
    }
    handleUploadFinished(event) 
    {
        // Get the list of uploaded files
        const uploadedFiles = event.detail.files;
        this.docId=uploadedFiles[0].documentId;
        this.docName=uploadedFiles[0].name+' uploaded successfully';        
        this.uploadFileContent();
    }

    uploadFileContent()
    {
        uploadFileContent({recordId:this.docId,recordTypeName:this.recordTypeName})
        .then(res=>{
            console.log('success file uploaded' + res);
            if(res !== 'Success')
            {
                this.showToast('Error',res,'error');
                console.log('test11111');
                //  const evt = new ShowToastEvent({
                //     title: 'Error',
                //     message: res,
                //     variant: 'error',
                //     mode: 'dismissable'
                // });
                // this.dispatchEvent(evt); 
            }
            else
            {
                this.showToast('Success','File uploaded successfully.','success');
                console.log('success file upload');
                this.deleteFile();
            }
        })
        .catch(error=>{
            console.log('error after file upload= '+JSON.stringify(error));
        })
    }

    deleteFile()
    {
        deleteFile({docId:this.docId,recordId:this.recordId})
        .then(res=>{
            console.log('get file deletion success');
        })
        .catch(error=>{
            console.log('error in file deletion= '+JSON.stringify(error));
        })
    }
}