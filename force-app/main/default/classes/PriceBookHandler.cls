/*****
* Modified by Aakash Jain[05-01-2026]
* Test Class: 
* Description: 
* Referenced From : 
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
  Aakash Jain		05-01-26		Changed Synchronous DML processes into Asynchronous DML processes
****************************************************/
global class PriceBookHandler {
     @InvocableMethod (label = 'Account flow' description = 'get account Id')   
     public static void  getAccountID ( List<Id> ids) {
         system.debug('idsidsidsids' + ids);
         createPBEForReseller(ids[0]);
     }
     public static string  gsRecordTypeID = Schema.getGlobalDescribe().get('PriceBook2').getDescribe().getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();
     public static string  gsProdRecordTypeID = Schema.getGlobalDescribe().get('Product2').getDescribe().getRecordTypeInfosByName().get('Microsoft').getRecordTypeId();

    /* webservice static void  getAccountRecordID (String accoundId) {
         createPBEForReseller(accoundId);
     }*/
     // Standard PriceBook
     public static List<PriceBook2> checkPriceBookExist(String accountId){
         
        List<PriceBook2> lstRSPB = [Select Id,Pricebook2.IsStandard, Account__c, Account__r.Service_Discount__c, Account__r.Software_Discount__c From PriceBook2                             Where IsActive = true and Account__c =:  accountId limit 1];
        system.debug('=====objRSPB==='+lstRSPB);         
        
        
        List<PriceBook2> lstPriceBook2 = new List<PriceBook2> ();
        if(lstRSPB.isEmptY()){
            for(Account objAcc: [Select ID, Name, RecordType.Name, CreatedBy.name, Service_Discount__c, Software_Discount__c From Account 
                                Where (RecordType.DeveloperName  = 'Reseller_Account' OR RecordType.DeveloperName  = 'MS_Customer')and ID =: accountId]){
                PriceBook2 objPricebook = new PriceBook2();
                objPricebook.RecordTypeId = gsRecordTypeID;
                objPricebook.IsActive = true;
                objPricebook.Account__c = objAcc.Id;
                objPricebook.Description = objAcc.Name;
                objPricebook.Name = objAcc.Name +'-'+ 'PB';
                lstPriceBook2.add(objPricebook);
            }
            system.debug('====lstPriceBook2=='+lstPriceBook2);
            if(!lstPriceBook2.isEmpty()){
                insert lstPriceBook2;
                return lstPriceBook2;
            }
        }
        return lstRSPB;
     }
     
     //Reseller Pricebook entries 
     public static void createPBEForReseller(String accountId){
        system.debug('accountIdaccountIdaccountId' + accountId);
        List<Pricebookentry> lstResellerPBEntries = new List<Pricebookentry>();
        Map<Id, Pricebookentry> mapUpsert = new map<Id, Pricebookentry>();
        Map<String, Pricebookentry> mapPB = new Map<String, Pricebookentry>();
        Map<String, Pricebookentry> mapPBSoftware = new Map<String, Pricebookentry>();
        Map<String, Pricebookentry> mapStdPB = new Map<String, Pricebookentry>();
        Set<String> setPBID = new Set<String>();

        try{
        //check if pricebook present or not .
        List<PriceBook2> lstRSPB = checkPriceBookExist(accountId);
        system.debug('=====lstRSPB==='+lstRSPB);
        if(!lstRSPB.isEmpty()){
            // get existing Pricebook entries for Pricebook created above and the current account
            for(PricebookEntry objExistingPBN :[Select Id, name, UnitPrice, Product2Id,Product2.Family, Pricebook2Id, Pricebook2.Account__c From PricebookEntry
                                                            Where IsActive = true 
                                                            and Pricebook2Id = :lstRSPB[0].Id and Pricebook2.Account__c =: accountId ]){
                /*String cccountid15Digit ='';
                if(String.valueof(objExistingPBN.Pricebook2.Account__c).length() > 15){
                   cccountid15Digit = AccountId.substring(0, 15);
                }*/
                if(objExistingPBN.Product2.Family == 'OnlineService'){
                    String key = objExistingPBN.Product2Id+'-'+objExistingPBN.Pricebook2.Account__c+'-'+objExistingPBN.Product2.Family;
                    system.debug('=====key==='+key);                    
                    mapPB.put(key, objExistingPBN);
                }
                if(objExistingPBN.Product2.Family == 'software'){
                    String key = objExistingPBN.Product2Id+'-'+objExistingPBN.Pricebook2.Account__c+'-'+objExistingPBN.Product2.Family;
                    system.debug('=====key==='+key);    
                    mapPBSoftware.put(key, objExistingPBN);
                }
            }
            system.debug('=mapPB='+mapPB.size()+'=='+mapPB);
            system.debug('=mapPBSoftware='+mapPBSoftware.size()+'=='+mapPBSoftware);
            
            // get All Products for Microsoft
            Map<ID, Product2> mapProducts = new Map<Id, Product2>([Select Id, Family, SKU_ID__c, Product_Unique_Code__c, ProductCode,Name, ERP_Price__c, Unit_Price__c                                                       From Product2 
                                                                   Where RecordTypeId =: gsProdRecordTypeID and  SKU_ID__c != null   limit 50000]);
            
            system.debug('=mapProducts='+mapProducts.size()+'=='+mapProducts);       
            
            String stdPBId = [Select Id, name From Pricebook2 Where IsActive = true and Name = 'Standard Price Book' limit 1].ID;
            Map<String, PricebookEntry> mapStdEPB = new Map<String, PricebookEntry>();
            // Get the standard Pricebook entries for all the products fetched via above query
            for(PricebookEntry objStdPBEntry : [Select Id, name, UnitPrice, Product2Id,Product2.Family, Pricebook2Id From PricebookEntry 
                                                Where IsActive = true and Pricebook2.IsStandard = true and Product2.RecordType.Name = 'Microsoft' and 
                                                Pricebook2Id =: stdPBId and Product2Id IN : mapProducts.keyset()]){
                mapStdEPB.put(objStdPBEntry.Product2Id, objStdPBEntry);                      
            }                                                                                            
            system.debug('=mapStdEPB ='+mapStdEPB.size()+'==='+mapStdEPB);
            // If Standard pricebook entry not present then create a new std entry for product
            //if(!mapStdEPB.isEmpty()){
                for(Product2 objProd : mapProducts.values()){
                    if(!mapStdEPB.containsKey(objProd.ID)){                    
                        PricebookEntry objPricebookentry = new PricebookEntry();
                        objPricebookentry.Pricebook2Id = stdPBId;
                        objPricebookentry.Product2Id = objProd.ID;
                        objPricebookentry.UnitPrice = 0;
                        objPricebookentry.IsActive = true;
                        mapUpsert.put(objProd.Id, objPricebookentry);
                    }
                }
            system.debug('=mapUpsert==='+mapUpsert.size()+'=='+mapUpsert);
            if (!mapUpsert.isEmpty()) {
                system.debug('mapUpsert'+mapUpsert.size());
                System.enqueueJob(new StdPBInsertQueueable(  new List<PricebookEntry>(mapUpsert.values())));
            }
            
            //}


            Decimal ERPPrice = 0;
            for(Product2 objProduct : mapProducts.values()){
                //service
                if(objProduct.ERP_Price__c == null){ ERPPrice = 0;}
                else{ ERPPrice = objProduct.ERP_Price__c;}

                String matchkey = objProduct.Id+'-'+accountId+'-'+objProduct.Family;
                system.debug('=matchkey===='+matchkey);
                system.debug('=matchkey===='+!mapPB.containsKey(matchkey)+'=='+ mapPB.get(matchkey));
                if(!mapPB.containsKey(matchkey)){

                    if((objProduct.Family).equalsignoreCase ('OnlineService')){

                        PricebookEntry objRsellerEntry = new PricebookEntry();
                        objRsellerEntry.Pricebook2Id = lstRSPB[0].Id;
                        objRsellerEntry.Product2Id = objProduct.Id;
                        objRsellerEntry.Product_Family__c = 'OnlineService';     
                      
                        if(lstRSPB[0].Account__c != null && lstRSPB[0].Account__r.Service_Discount__c != null && lstRSPB[0].Account__r.Service_Discount__c != 0){    objRsellerEntry.UnitPrice = ERPPrice - (ERPPrice * lstRSPB[0].Account__r.Service_Discount__c/100);
                        }else{
                            objRsellerEntry.UnitPrice = ERPPrice;
                        }
                        objRsellerEntry.IsActive = true;
                        system.debug('objRsellerEntrservice==='+objRsellerEntry.UnitPrice);
                        lstResellerPBEntries.add(objRsellerEntry);
                       
                    }// if service
                    
                }//if
                else{
                    PricebookEntry objRsellerEntry = new PricebookEntry();
                    objRsellerEntry.Id = mapPB.get(matchkey).ID;
                    if(lstRSPB[0].Account__c != null && lstRSPB[0].Account__r.Service_Discount__c != null && lstRSPB[0].Account__r.Service_Discount__c != 0){             
                        objRsellerEntry.UnitPrice = ERPPrice - (ERPPrice * lstRSPB[0].Account__r.Service_Discount__c/100);
                    }else{
                        objRsellerEntry.UnitPrice = ERPPrice;
                    }
                    objRsellerEntry.IsActive = true;
                    system.debug('objRsellerEntrservice==='+objRsellerEntry.UnitPrice);
                    lstResellerPBEntries.add(objRsellerEntry);
                }
                
                 if(!mapPBSoftware.containsKey(matchkey)){

                    if((objProduct.Family).equalsignoreCase ('software')){

                        PricebookEntry objRsellerEntry = new PricebookEntry();
                        objRsellerEntry.Pricebook2Id = lstRSPB[0].Id;
                        objRsellerEntry.Product2Id = objProduct.Id;
                        objRsellerEntry.Product_Family__c = 'software';     
                      
                        if(lstRSPB[0].Account__c != null && lstRSPB[0].Account__r.Software_Discount__c != null && lstRSPB[0].Account__r.Software_Discount__c != 0){    objRsellerEntry.UnitPrice = ERPPrice - (ERPPrice * lstRSPB[0].Account__r.Software_Discount__c/100);
                        }else{
                            objRsellerEntry.UnitPrice = ERPPrice;
                        }
                        objRsellerEntry.IsActive = true;
                        system.debug('objRsellerEntrservice==='+objRsellerEntry.UnitPrice);
                        lstResellerPBEntries.add(objRsellerEntry);
                       
                    }// if software
                    
                }//if
                else{
                    PricebookEntry objRsellerEntry = new PricebookEntry();
                    objRsellerEntry.Id = mapPBSoftware.get(matchkey).ID;
                    if(lstRSPB[0].Account__c != null && lstRSPB[0].Account__r.Software_Discount__c != null && lstRSPB[0].Account__r.Software_Discount__c != 0){             
                        objRsellerEntry.UnitPrice = ERPPrice - (ERPPrice * lstRSPB[0].Account__r.Software_Discount__c/100);
                    }else{
                        objRsellerEntry.UnitPrice = ERPPrice;
                    }
                    objRsellerEntry.IsActive = true;
                    system.debug('objRsellerEntrservice==='+objRsellerEntry.UnitPrice);
                    lstResellerPBEntries.add(objRsellerEntry);
                }
                
            }
            
            system.debug('==lstResellerPBEntries=='+lstResellerPBEntries);
            system.debug('==lstResellerPBEntries=='+lstResellerPBEntries.size());
            
            if(!lstResellerPBEntries.isEmpty()){
                system.debug('lstResellerPBEntries'+lstResellerPBEntries.size());
                System.enqueueJob(new ResellerPBEntriesUpsert(  new List<PricebookEntry>(lstResellerPBEntries)));
                //upsert lstResellerPBEntries;
            }
        } 
        }catch(Exception ex){
            system.debug('==Price Handler exception =='+ex.getmessage());
            system.debug('==Price Handler exception =='+ex.getLineNumber());

        }           
    }
    
    
    /* This method is used for creation of first time default master pricesbook (Master ERP and Master Unit) */
    public static void createMasterPB(){
        List<Pricebook2> lstPriceBook2 = new List<Pricebook2>();
        Map<String,PriceBook2> mapMasterPB = new Map<String, PriceBook2>();
        for(PriceBook2 objMaster: [Select Name,IsActive, Id From PriceBook2 Where Name IN ('Master ERP PriceBook', 'Master Unit PriceBook')]){
            mapMasterPB.put(objMaster.Name, objMaster);
        }
        if(!mapMasterPB.isEmpty()){
            if(!mapMasterPB.containskey('Master ERP PriceBook')){               
                PriceBook2 objPricebook = new PriceBook2();
                objPricebook.RecordTypeId = gsRecordTypeID;             
                objPricebook.IsActive = true;
                objPricebook.Name = 'Master ERP PriceBook';
                lstPriceBook2.add(objPricebook);           
            }
            if(!mapMasterPB.containskey('Master Unit PriceBook')){
                PriceBook2 objPricebook = new PriceBook2();
                objPricebook.RecordTypeId = gsRecordTypeID;
                objPricebook.IsActive = true;
                objPricebook.Name = 'Master Unit PriceBook';
                lstPriceBook2.add(objPricebook);           
            }           
        }else{
                PriceBook2 objPricebook = new PriceBook2();
                objPricebook.RecordTypeId = gsRecordTypeID;
                objPricebook.IsActive = true;
                objPricebook.Name = 'Master ERP PriceBook';
                lstPriceBook2.add(objPricebook);           
                
                PriceBook2 objPricebook1 = new PriceBook2();
                objPricebook1.RecordTypeId = gsRecordTypeID;
                objPricebook1.IsActive = true;
                objPricebook1.Name = 'Master Unit PriceBook';
                lstPriceBook2.add(objPricebook1);           
        }
        system.debug('===lstPriceBook2==='+lstPriceBook2);
        if(!lstPriceBook2.isEmpty()){
            insert lstPriceBook2;
        }
    }
    
    public static void createStdPBEntry(Map<string,Product2> mapProductsp){
        // get All Products for Microsoft
        Map<Id, Pricebookentry> mapInsert = new map<Id, Pricebookentry>();
        Map<ID, Product2> mapProducts = new Map<Id, Product2>([Select Id, Family, SKU_ID__c, Product_Unique_Code__c, ProductCode,Name, ERP_Price__c, Unit_Price__c                                                       From Product2 
                                                               Where ID IN : mapProductsp.keyset() and RecordTypeId =: gsProdRecordTypeID and  SKU_ID__c != null  limit 50000]);
        
        system.debug('=mapProducts='+mapProducts.size()+'=='+mapProducts);       
        
        String stdPBId = [Select Id, name From Pricebook2 Where IsActive = true and Name = 'Standard Price Book' limit 1].ID;
        Map<String, PricebookEntry> mapStdEPB = new Map<String, PricebookEntry>();
        // Get the standard Pricebook entries for all the products fetched via above query
        for(PricebookEntry objStdPBEntry : [Select Id, name, UnitPrice, Product2Id,Product2.Family, Pricebook2Id From PricebookEntry 
                                            Where IsActive = true and Pricebook2.IsStandard = true and Product2.RecordType.Name = 'Microsoft' and 
                                            Pricebook2Id =: stdPBId and Product2Id IN : mapProducts.keyset()]){
            mapStdEPB.put(objStdPBEntry.Product2Id, objStdPBEntry);                      
        }                                                                                            
        system.debug('=mapStdEPB ='+mapStdEPB.size()+'==='+mapStdEPB);
        // If Standard pricebook entry not present then create a new std entry for product
        //if(mapStdEPB.isEmpty()){
            for(Product2 objProd : mapProducts.values()){
                if(!mapStdEPB.containsKey(objProd.ID)){                    
                    PricebookEntry objPricebookentry = new PricebookEntry();
                    objPricebookentry.Pricebook2Id = stdPBId;
                    objPricebookentry.Product2Id = objProd.ID;
                    objPricebookentry.UnitPrice = 0;
                    objPricebookentry.IsActive = true;
                    mapInsert.put(objProd.Id, objPricebookentry);
                }
            }
            system.debug('=mapInsert==='+mapInsert.size()+'=='+mapInsert);
            if(!mapInsert.isEmpty()){
                insert mapInsert.values();
            }
        //}
    }
    
    // Master price book entries
    public static void fetchPrices(Map<string,Product2> mapProd){
        Map<String, Product2> mapProducts = new Map<String, Product2>([Select Id, Family, SKU_ID__c, Product_Unique_Code__c, ProductCode,Name, ERP_Price__c, Unit_Price__c From Product2 Where RecordTypeId =: gsProdRecordTypeID and  SKU_ID__c != null and ID IN:mapProd.keySet()]);
        
        //First Create PriceBook Master ERP and Master Unit 
        PriceBookHandler.createMasterPB();
        PriceBookHandler.createStdPBEntry(mapProducts);
        
        String masterERPPBId;
        String masterUnitPBId;               
        List<Pricebookentry> listPricebookentries = new List<Pricebookentry>(); 
        Map<String, PricebookEntry> mapPBMasterE = new Map<String, PricebookEntry>();
        Map<String, PricebookEntry> mapPBMasterU = new Map<String, PricebookEntry>();
        
        //get the Master Pricebook
        for(PriceBook2 objMaster: [Select Name,IsActive, Id From PriceBook2 Where Name IN ('Master ERP PriceBook', 'Master Unit PriceBook')]){
            if(objMaster.Name == 'Master ERP PriceBook'){
                masterERPPBId = objMaster.Id;
            }
            else if(objMaster.Name == 'Master Unit PriceBook'){
                masterUnitPBId = objMaster.Id;
            }
        }       
        system.debug('===masterERPPBId======='+masterERPPBId +'=masterUnitPBId=='+masterUnitPBId);
        
        //Existing master Pricbook entry 
        List<PricebookEntry> lstPB = [Select Id, name, UnitPrice, Product2Id, Product2.Family, Product2.ERP_Price__c,Product2.Unit_Price__c, Pricebook2Id,   Pricebook2.IsStandard From PricebookEntry Where Product2Id IN: mapProducts.keyset() 
                                                        and (Pricebook2Id = :masterERPPBId OR  Pricebook2Id =:masterUnitPBId) and IsActive = true];
        system.debug('=======lstPB =='+lstPB);
        
        for(PricebookEntry objPE: lstPB){  
            if(objPE.Pricebook2Id == masterERPPBId){
                String key = objPE.Product2Id+'-'+objPE.Pricebook2Id+'-'+objPE.Product2.Family;
                mapPBMasterE.put(key, objPE);
            }
            if(objPE.Pricebook2Id == masterUnitPBId){
                String key = objPE.Product2Id+'-'+objPE.Pricebook2Id+'-'+objPE.Product2.Family;
                mapPBMasterU.put(key, objPE);
            }
        }
        system.debug('=======mapPBMasterE =='+mapPBMasterE.size()+'=='+mapPBMasterE);
        system.debug('=======mapPBMasterU =='+mapPBMasterU.size()+'=='+mapPBMasterU);
        
        // Master ERP                                                     
        if(mapPBMasterE.isEmpty()){
            //Insert
            Decimal unitprice = 0;
            Decimal erpPrice = 0;
            for(Product2 objmasterP : mapProducts.values()){
                    if(objmasterP.ERP_Price__c == null){erpPrice = 0;}else{erpPrice =objmasterP.ERP_Price__c;}
                    //Mster ERP PB
                    PricebookEntry objERPPB = new PricebookEntry();
                    objERPPB.Pricebook2Id = masterERPPBId;
                    objERPPB.Product2Id = objmasterP.Id;
                    objERPPB.UnitPrice = erpPrice;
                    objERPPB.IsActive = true;                   
                    objERPPB.Product_Family__c = objmasterP.Family;         
                    listPricebookentries.add(objERPPB);
            }//for 
            system.debug('listPricebookentries if====' + listPricebookentries.size() +'=='+listPricebookentries);
        }
        else{
            Decimal unitprice = 0;
            for(Product2 objmasterP : mapProducts.values()){
                String keyERP = objmasterP.Id+'-'+masterERPPBId+'-'+objmasterP.Family;
                String keyUnit = objmasterP.Id+'-'+masterUnitPBId+'-'+objmasterP.Family;
                
                if(mapPBMasterE.containsKey(keyERP)){
                    //update
                    system.debug('keyERP if =====' + keyERP);
                    PricebookEntry objPricebookentry = new PricebookEntry();
                    objPricebookentry.Id = mapPBMasterE.get(keyERP).ID;
                    if(mapPBMasterE.get(keyERP).Product2.ERP_Price__c == null){unitprice = 0;}else{unitprice = mapPBMasterE.get(keyERP).Product2.ERP_Price__c;}
                    
                    objPricebookentry.UnitPrice = unitprice;
                    listPricebookentries.add(objPricebookentry);

                    
                }else if(!mapPBMasterE.containsKey(keyERP)){
                     system.debug('objmasterP====' + objmasterP.Family+'=='+objmasterP);
                    //insert
                    if(objmasterP.ERP_Price__c == null){unitprice = 0;}else{unitprice =objmasterP.ERP_Price__c;}
                    
                    PricebookEntry objERPPB = new PricebookEntry();
                    objERPPB.Pricebook2Id = masterERPPBId;
                    objERPPB.Product2Id = objmasterP.Id;
                    objERPPB.UnitPrice = unitprice;
                    objERPPB.IsActive = true;                   
                    objERPPB.Product_Family__c = objmasterP.Family;  
                    system.debug('objERPPB else=====' + objERPPB);
                    listPricebookentries.add(objERPPB);
                }               
            }            
            system.debug('listPricebookentries =erp=' + listPricebookentries.size() +'=='+listPricebookentries);
        }

        // Master Unit                                                    
        if(mapPBMasterU.isEmpty()){
            //Insert
            Decimal unitprice = 0;
            for(Product2 objmasterP : mapProducts.values()){
                if(objmasterP.Unit_Price__c == null){unitprice = 0;}else{unitprice =objmasterP.Unit_Price__c;}
                PricebookEntry objunitPB = new PricebookEntry();
                objunitPB.Pricebook2Id = masterUnitPBId;
                objunitPB.Product2Id = objmasterP.Id;
                objunitPB.UnitPrice = unitprice;
                objunitPB.IsActive = true;
                objunitPB.Product_Family__c = objmasterP.Family;                
                listPricebookentries.add(objunitPB);    
                
            }//for 
            system.debug(' master listPricebookentries if====' + listPricebookentries.size() +'=='+listPricebookentries);
        }
        else{
            Decimal unitprice = 0;
            for(Product2 objmasterP : mapProducts.values()){
                String keyUnit = objmasterP.Id+'-'+masterUnitPBId+'-'+objmasterP.Family;
                
                if(mapPBMasterU.containsKey(keyUnit)){
                    //update
                    PricebookEntry objPricebookentry = new PricebookEntry();
                    objPricebookentry.Id = mapPBMasterU.get(keyUnit).ID;
                    if(mapPBMasterU.get(keyUnit).Product2.Unit_Price__c == null){unitprice = 0;}else{unitprice = mapPBMasterU.get(keyUnit).Product2.Unit_Price__c;}                   
                    objPricebookentry.UnitPrice = unitprice;
                    system.debug('objUnitPB objPricebookentry if =====' + objPricebookentry); 
                    listPricebookentries.add(objPricebookentry);

                }else if(!mapPBMasterU.containsKey(keyUnit)){
                    //insert
                    if(objmasterP.Unit_Price__c == null){unitprice = 0;}else{unitprice =objmasterP.Unit_Price__c;}
                    
                    PricebookEntry objUnitPB = new PricebookEntry();
                    objUnitPB.Pricebook2Id = masterUnitPBId;
                    objUnitPB.Product2Id = objmasterP.Id;
                    objUnitPB.UnitPrice = unitprice;
                    objUnitPB.IsActive = true;                   
                    objUnitPB.Product_Family__c = objmasterP.Family;  
                    system.debug('objUnitPB else=====' + objUnitPB);                        
                    listPricebookentries.add(objUnitPB);

                }               
            }            
            system.debug('listPricebookentries Unit ==' + listPricebookentries.size() +'=='+listPricebookentries);
        }
        system.debug('End====' + listPricebookentries.size());
        if(!listPricebookentries.isEmpty()){
           upsert listPricebookentries;
        }
    }
}