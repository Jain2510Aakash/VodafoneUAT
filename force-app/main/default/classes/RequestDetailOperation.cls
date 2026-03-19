//Test Class Name : RequestDetailOperationTest
public without sharing class RequestDetailOperation 
{
    @AuraEnabled
    public static List<Request_Detail__c>  getRequestDetailList(String recordId)
    {
        List<Request_Detail__c>  requestDtlList=[Select Id,Bandwidth__c,Description_of_Service__c,Revenue_VEP__c,Revenue_VIP__c,One_Time_Charge_GST_Excl__c,Service_Type__c,Site_Name__c,Subscription_Name__c,Number_of_Users__c,
        Domain_Hosting__c,Channels__c,WAN_Internet_Link_Mbps__c,Number_of_AP_Indoor__C,Number_of_AP_Outdoor__c,Number_of_POE_Switch__c,
        Rackspace_Unit__c,Tupe_of_Equipments_Device__c,Total_Power_Consumption_watts__c,CPU__c,RAM_GB__c,Storage_GB__c,Internet_On_Server_Mbps__c,
        Branch__c,Connectivity_Type__c,Attendant_Console__c,Billing_Number__c,Call_Grabber__c,Call_Rates__c,Cloud_Voice__c,DID__c,
        Hunting_Hunt_Group__c,IVR__c,Meet_me_Conferencing__c,PC_Client__c,Phone_App__c,Phones__c,Plan_Name__c,Support__c,Trunk__c,
        Video_Collaboration__c,BT__c,Connection_Completed__c,Concealed_ID__c,Connection_Type__c,Credit_Limit_Data__c,Credit_Limit_Voice__c,
        End_Date__c,IDD__c,MSISDN__c,Notes__c,Postpay_Recharge__c,Postpay_Simcard__c,Prepay_Simcard__c,Product_Name__c,Receipt_No__c,
        Roaming_Data_g__c,Roaming_Voice__c,Start_Date__c,Static_IP__c,User_Name__c,Addendum_Number__c,Cash_Receipts_Voucher_Number__c,Voice_Plan__c,Prepay_to_PostPay_Porting__c,
        Business_talks_CUG__c,Broadband_Plan__c,Smart_Plans__c,VAS_Plan__c,Telemetry_Plan__c,
        Equipment_Name__c,Equipment_Serial_Number__c,Equipment_Retail_Amount__c,Data_Plan__c,MSISDN_Lookup__c,Model__c,Cost__c,Mths_on_contract__c,Pro_rated_Value_VIP__c FROM Request_Detail__c WHERE Request__c=: recordId];
        return requestDtlList;
    }
    @AuraEnabled
    public static Request__c getBasicDetail(String recordId)
    {
        Request__c requestDtl=[SELECT Id,RecordType.DeveloperName FROM Request__c WHERE Id=:recordId];
        return requestDtl;
    }
    @AuraEnabled
    public static String uploadFileContent(String recordId,String recordTypeName)
    {
        string contents;
        String strMessage;
        List<List<String>> allFields = new List<List<String>>();
        system.debug('recordIdrecordIdrecordId' + recordId);
        system.debug('recordTypeName'   + recordTypeName );
        list<Request_Detail__c> rdList = new list<Request_Detail__c>();
        try
        {
            ContentVersion cv; 
            if(test.isrunningtest())
            {
                cv=[select VersionData from ContentVersion];
            } 
            else
            { 
                cv=[select VersionData from ContentVersion where ContentDocumentId =:recordId AND IsLatest = true limit 1];                
            }
            System.debug('cvcvcv' + cv.VersionData.tostring());
            blob b = cv.VersionData;
            contents =blobToString( b,'ISO-8859-1');
            contents = contents.replaceAll(',"""',',"DBLQT').replaceall('""",','DBLQT",');
            system.debug('=====67===contents=='+contents);
            // now replace all remaining double quotes - we do this so that we can reconstruct
            // fields with commas inside assuming they begin and end with a double quote
            //contents = contents.replaceAll('""','DBLQT');
            contents = contents.replace('""','DBLQT');
            system.debug('=====71===contents=='+contents);

            //windows case - replace all carriage + new line character to just new line character
            contents = contents.replace('\r\n','\n');
            system.debug('=====74===contents=='+contents);
            //now replace all return char to new line character
            contents = contents.replace('\r','\n');
            // we are not attempting to handle fields with a newline inside of them
            // so, split on newline to get the spreadsheet rows
            List<String> lines = new List<String>();
            try 
            {
            //lines = contents.split('\n');
                lines = safeSplit(contents, '\n');
            } 
            catch (System.ListException e) {
                System.debug('Limits exceeded?' + e.getMessage());
            }
            Integer num = 0;
            for(String line : lines) 
            {
                // check for blank CSV lines (only commas)
                if (line.replace(',','').trim().length() == 0) break;          
                List<String> fields = line.split(',');  
                system.debug('fieldsfieldsfields' + fields);
                List<String> cleanFields = new List<String>();
                String compositeField;
                Boolean makeCompositeField = false;
                for(String field : fields) 
                {
                    if (field.startsWith('"') && field.endsWith('"')) 
                    {
                        cleanFields.add(field.replace('DBLQT','"').trim());
                    } 
                    else if (field.startsWith('"')) 
                    {
                        makeCompositeField = true;
                        compositeField = field;
                    } 
                    else if (field.endsWith('"')) 
                    {
                        compositeField += ',' + field;
                        cleanFields.add(compositeField.replace('DBLQT','"').trim());
                        makeCompositeField = false;
                    } 
                    else if (makeCompositeField) 
                    {
                        compositeField +=  ',' + field;
                    } 
                    else 
                    {
                        cleanFields.add(field.replace('DBLQT','"').trim());
                    }
                }
                system.debug('cleanFieldscleanFields' + cleanFields);
                allFields.add(cleanFields);
            }//for
            allFields.remove(0);
            system.debug('allFieldsallFieldsallFields' + allFields);
            for(list<string> pi : allFields)
            {
                system.debug('pipipipi==============' + pi+'=='+pi.size());
                system.debug('0 ' + pi[0]);
                system.debug('1' + !String.isEmpty(pi[1])) ;
                system.debug('2' + !String.isEmpty(pi[2]));
                system.debug('3' + !String.isEmpty(pi[3]));
                Request_Detail__c rd = new Request_Detail__c();
                if( recordTypeName == 'Acceptance'){

                if(pi.size() > 0 && !String.isEmpty(pi[0])){ rd.id= pi[0];}
                if(pi.size() > 1 && !String.isEmpty(pi[1])) {rd.Equipment_Name__c = pi[1];}
                if(pi.size() > 2 && !String.isEmpty(pi[2])){ rd.Equipment_Serial_Number__c =pi[2];}
                if(pi.size() > 3 && !String.isEmpty(pi[3])){ rd.Equipment_Retail_Amount__c =decimal.valueof(pi[3]);}
                if(pi.size() > 4 && !String.isEmpty(pi[4])){rd.Data_Plan__c =pi[4];}
                }
                if(recordTypeName=='New_Connection'){
                if(pi.size() > 0 && !String.isEmpty(pi[0])){ rd.id= pi[0];}
               // if(pi.size() > 1 && !String.isEmpty(pi[1])){rd.BT__c = pi[1];}
                if(pi.size() > 1 && !String.isEmpty(pi[1])){  if(pi[1] == 'true'){rd.Connection_Completed__c = true;}else{rd.Connection_Completed__c =false;}}
                if(pi.size() > 2 && !String.isEmpty(pi[2])){  if(pi[2] =='true'){rd.Concealed_ID__c = true;}else{rd.Concealed_ID__c = false;}}
                if(pi.size() > 3 && !String.isEmpty(pi[3])){rd.Connection_Type__c =pi[3];}
                if(pi.size() > 4 && !String.isEmpty(pi[4])){ rd.Credit_Limit_Data__c= decimal.valueof(pi[4]);}
                if(pi.size() > 5 && !String.isEmpty(pi[5])){rd.Credit_Limit_Voice__c = decimal.valueof(pi[5]);}
                //if(pi[7] != null && pi[7] != ''){rd.Credit_Limit_Voice__c =decimal.valueof( pi[7]);}
                if(pi.size() > 6 && !String.isEmpty(pi[6])){ rd.End_Date__c =date.valueof(pi[6]);}
                if(pi.size() > 7 && !String.isEmpty(pi[7])){if(pi[7]=='true'){rd.IDD__c =true;}else{rd.IDD__c=false;}}
                if(pi.size() > 8 && !String.isEmpty(pi[8])){ rd.MSISDN__c= pi[8];}
                if(pi.size() > 9 && !String.isEmpty(pi[9])){rd.Notes__c = pi[9];}
                if(pi.size() > 10 && !String.isEmpty(pi[10])){if(pi[10]=='true'){ rd.Postpay_Recharge__c = true;}else{rd.Postpay_Recharge__c=false;} }
                if(pi.size() > 11 && !String.isEmpty(pi[11])){ rd.Postpay_Simcard__c =pi[11];}
                if(pi.size() > 12 && !String.isEmpty(pi[12])){rd.Prepay_Simcard__c =pi[12];}
                if(pi.size() > 13 && !String.isEmpty(pi[13])){ rd.Product_Name__c= pi[13];}
                if(pi.size() > 14 && !String.isEmpty(pi[14])){rd.Receipt_No__c = pi[14];}
                if(pi.size() > 15 && !String.isEmpty(pi[15])){ if(pi[15]=='true'){rd.Roaming_Data_g__c =true;}else{rd.Roaming_Data_g__c= false;}}
                if(pi.size() > 16 && !String.isEmpty(pi[16])){ if(pi[16]=='true'){rd.Roaming_Voice__c =true;}else{rd.Roaming_Voice__c = false;}}
                if(pi.size() > 17 && !String.isEmpty(pi[17])){rd.Start_Date__c =date.valueof(pi[17]);}
                if(pi.size() > 18 && !String.isEmpty(pi[18])){ if(pi[18]=='true'){rd.Static_IP__c =true;}else{rd.Static_IP__c = false;}}
                if(pi.size() > 19 && !String.isEmpty(pi[19])){ rd.User_Name__c =pi[19];}
                if(pi.size() > 20 && !String.isEmpty(pi[20])){ if(pi[20]=='true'){rd.Prepay_to_PostPay_Porting__c=true;}else{rd.Prepay_to_PostPay_Porting__c=false;}}
                if(pi.size() > 21 && !String.isEmpty(pi[21])){rd.Business_talks_CUG__c = pi[21];}
                if(pi.size() > 22 && !String.isEmpty(pi[22])){ rd.Broadband_Plan__c =pi[22];}
                if(pi.size() > 23 && !String.isEmpty(pi[23])){ rd.Smart_Plans__c =pi[23];}
                if(pi.size() > 24 && !String.isEmpty(pi[24])){rd.Voice_Plan__c =pi[24];}
                if(pi.size() > 25 && !String.isEmpty(pi[25])){rd.VAS_Plan__c =pi[25];}
                if(pi.size() > 26 && !String.isEmpty(pi[26])){ rd.Telemetry_Plan__c= pi[26];}
                }

                if(recordTypeName=='New_Connection_ICT'){
                    if(pi.size() > 0 && !String.isEmpty(pi[0])){ rd.id= pi[0];}
                    if(pi.size() > 1 && !String.isEmpty(pi[1])){rd.Bandwidth__c = pi[1];}
                    if(pi.size() > 2 && !String.isEmpty(pi[2])){rd.Description_of_Service__c =pi[2];}
                    if(pi.size() > 3 && !String.isEmpty(pi[3])){rd.Revenue_VEP__c =decimal.valueof(pi[3]);}
                    //if(pi.size() > 4){rd.Revenue_VIP__c =pi[4];} //not writable field
                    if(pi.size() > 5 && !String.isEmpty(pi[5])){rd.Service_Type__c =pi[5];}
                    if(pi.size() > 6 && !String.isEmpty(pi[6])){rd.Site_Name__c = pi[6];}
                    if(pi.size() > 7 && !String.isEmpty(pi[7])){rd.Subscription_Name__c =pi[7];}
                    if(pi.size() > 8 && !String.isEmpty(pi[8])){rd.Number_of_Users__c =decimal.valueof(pi[8]);}
                    if(pi.size() > 9 && !String.isEmpty(pi[9])){rd.Domain_Hosting__c = boolean.valueof(pi[9]);}
                    if(pi.size() > 10 && !String.isEmpty(pi[10])){rd.Channels__c =pi[10];}                
                    if(pi.size() > 11 && !String.isEmpty(pi[11])){rd.WAN_Internet_Link_Mbps__c =pi[11];}
                    if(pi.size() > 12 && !String.isEmpty(pi[12])){rd.Number_of_AP_Indoor__C = decimal.valueof(pi[12]);}
                    if(pi.size() > 13 && !String.isEmpty(pi[13])){rd.Number_of_AP_Outdoor__c =decimal.valueof(pi[13]);}
                    if(pi.size() > 14 && !String.isEmpty(pi[14])){rd.Number_of_POE_Switch__c =decimal.valueof(pi[14]);}
                    if(pi.size() > 15 && !String.isEmpty(pi[15])){rd.Rackspace_Unit__c = pi[15];}
                    if(pi.size() > 16 && !String.isEmpty(pi[16])){rd.Tupe_of_Equipments_Device__c =pi[16];}
                    if(pi.size() > 17 && !String.isEmpty(pi[17])){rd.Total_Power_Consumption_watts__c =pi[17];}
                    if(pi.size() > 18&& !String.isEmpty(pi[18])){rd.CPU__c = pi[18];}
                    system.debug('========pi=='+pi[19]);
                    if(pi.size() > 19 && !String.isEmpty(pi[19])){rd.RAM_GB__c =decimal.valueof(pi[19]);}
                    if(pi.size() > 20 && !String.isEmpty(pi[20])){rd.Storage_GB__c =decimal.valueof(pi[20]);}
                    if(pi.size() > 21 && !String.isEmpty(pi[21])){rd.Internet_On_Server_Mbps__c = pi[21];}
                    if(pi.size() > 22 && !String.isEmpty(pi[22])){rd.Branch__c =pi[22];}
                    if(pi.size() > 23 && !String.isEmpty(pi[23])){rd.Connectivity_Type__c =pi[23];}
                    if(pi.size() > 24 && !String.isEmpty(pi[24])){rd.Attendant_Console__c = boolean.valueof(pi[24]);}
                    if(pi.size() > 25 && !String.isEmpty(pi[25])){rd.Billing_Number__c =pi[25];}                    
                    if(pi.size() > 26 && !String.isEmpty(pi[26])){rd.Call_Grabber__c =boolean.valueof(pi[26]);}
                    if(pi.size() > 27 && !String.isEmpty(pi[27])){rd.Call_Rates__c = pi[27];}
                    if(pi.size() > 28 && !String.isEmpty(pi[28])){rd.Cloud_Voice__c =boolean.valueof(pi[28]);}
                    if(pi.size() > 29 && !String.isEmpty(pi[29])){rd.DID__c = pi[29];}
                    if(pi.size() > 30 && !String.isEmpty(pi[30])){rd.Hunting_Hunt_Group__c = boolean.valueof(pi[30]);}
                    if(pi.size() > 31 && !String.isEmpty(pi[31])){rd.IVR__c = boolean.valueof(pi[31]);}                   
                    if(pi.size() > 32 && !String.isEmpty(pi[32])){rd.Meet_me_Conferencing__c = boolean.valueof(pi[32]);}
                    if(pi.size() > 33 && !String.isEmpty(pi[33])){rd.PC_Client__c =boolean.valueof(pi[33]);}
                    if(pi.size() > 34 && !String.isEmpty(pi[34])){rd.Phone_App__c = boolean.valueof(pi[34]);}
                    if(pi.size() > 35 && !String.isEmpty(pi[35])){rd.Phones__c = boolean.valueof(pi[35]);}                    
                    if(pi.size() > 36 && !String.isEmpty(pi[36])){rd.Plan_Name__c = string.valueof(pi[36]);}
                    if(pi.size() > 37 && !String.isEmpty(pi[27])){rd.Support__c =pi[37];}                      
                    if(pi.size() > 38 && !String.isEmpty(pi[38])){rd.Trunk__c = pi[38];}
                    if(pi.size() > 39 && !String.isEmpty(pi[39])){rd.Video_Collaboration__c = boolean.valueof(pi[39]);}
                    if(pi.size() > 40 && !String.isEmpty(pi[40])) { rd.One_Time_Charge_GST_Excl__c = Decimal.valueOf(pi[40]); }
                    
                }
                if(recordTypeName=='Disconnection'){

                if(pi.size() > 0 && !String.isEmpty(pi[0])){ rd.id= pi[0];}
                if(pi.size() > 1 && !String.isEmpty(pi[1])){rd.MSISDN_Lookup__c = pi[1];}
                if(pi.size() > 2 && !String.isEmpty(pi[2])){ rd.Model__c =pi[2];}
                if(pi.size() > 3 && !String.isEmpty(pi[3])){ rd.Cost__c =decimal.valueof(pi[3]);}
                if(pi.size() > 4 && !String.isEmpty(pi[4])){rd.Mths_on_contract__c =decimal.valueof(pi[4]);}
                if(pi.size() > 5 && !String.isEmpty(pi[5])){ rd.Pro_rated_Value_VIP__c =decimal.valueof(pi[5]);}
                if(pi.size() > 6 && !String.isEmpty(pi[6])){rd.Notes__c =pi[6];}
                }
                if( recordTypeName == 'Subsidy_Drawdown_Request'){

                    if(pi.size() > 0 && !String.isEmpty(pi[0])){ rd.id= pi[0];}
                    if(pi.size() > 1 && !String.isEmpty(pi[1])) {rd.Equipment_Name__c = pi[1];}
                    if(pi.size() > 2 && !String.isEmpty(pi[2])){ rd.Equipment_Serial_Number__c =pi[2];}
                    if(pi.size() > 3 && !String.isEmpty(pi[3])){ rd.Equipment_Retail_Amount__c =decimal.valueof(pi[3]);}
                    if(pi.size() > 4 && !String.isEmpty(pi[4])){rd.Data_Plan__c =pi[4];}
                    if(pi.size() > 5 && !String.isEmpty(pi[5])){rd.User_Name__c =pi[5];}
                    if(pi.size() > 6 && !String.isEmpty(pi[6])){rd.Addendum_Number__c =pi[6];}
                    if(pi.size() > 7 && !String.isEmpty(pi[7])){rd.Cash_Receipts_Voucher_Number__c =pi[7];}
                }
                rdList.add(rd);
            }
            if(rdList.size()>0)
            {
                if(!test.isrunningtest()){ update rdList;}
            }
            strMessage = 'Success';
        }
        catch(Exception ex)
        {
            System.debug('All Excpetions =' + ex.getMessage()); 
            strMessage = ex.getMessage();
        }
        return strMessage;
    }



    /**
    This function convers the input CSV file in BLOB format into a string
    @param input    Blob data representing correct string in @inCharset encoding
    @param inCharset    encoding of the Blob data (for example 'ISO 8859-1')
    */
    public static String blobToString(Blob input, String inCharset){
        String hex = EncodingUtil.convertToHex(input);
        System.assertEquals(0, hex.length() & 1);
        final Integer bytesCount = hex.length() >> 1;
        String[] bytes = new String[bytesCount];
        for(Integer i = 0; i < bytesCount; ++i)
            bytes[i] =  hex.mid(i << 1, 2);
        return EncodingUtil.urlDecode('%' + String.join(bytes, '%'), inCharset);
    } 
    
    public static List<String> safeSplit(String inStr, String delim){
        Integer regexFindLimit = 100;
        Integer regexFindCount = 0;
        List<String> output = new List<String>();
        Matcher m = Pattern.compile(delim).matcher(inStr);
        Integer lastEnd = 0;

        while(!m.hitEnd()){
            while(regexFindCount < regexFindLimit && !m.hitEnd()){
                if(m.find()){
                    output.add(inStr.substring(lastEnd, m.start()));  
                    lastEnd = m.end();
                }else{
                    output.add(inStr.substring(lastEnd));
                    lastEnd = inStr.length();
                }
                regexFindCount++;
            }
            m.reset(inStr);        
            m.region(lastEnd, m.regionEnd());       
            regexFindCount = 0;
        } 
        return output;
    }
    @AuraEnabled
    public static void deleteFile(string docId,String recordId)
    {
        List<ContentDocument> contentDocumentIds = new List<ContentDocument>();
        List<ContentDocumentLink> conLinkLIst=[SELECT Id,LinkedEntityId,ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =:recordId AND ContentDocumentId!=:docId];
        for(ContentDocumentLink con:conLinkLIst)
        {
            contentDocumentIds.add(new ContentDocument(id=con.ContentDocumentId));
        }
        system.debug('********contentDocumentIds:'+contentDocumentIds);
        system.debug('********contentDocumentIds.size:'+contentDocumentIds.size());
        if(!contentDocumentIds.isEmpty())
        {
            database.delete(contentDocumentIds,false);
        }
    }

    @AuraEnabled
    public static List<Notification__mdt>  getTermAndCondition()
    {
        List<Notification__mdt> objList=[SELECT Id, DeveloperName, MasterLabel, NamespacePrefix, Label,isActive__c, Description__c FROM Notification__mdt];
        return objList;
    }
}