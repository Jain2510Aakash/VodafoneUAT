/*
Created By          : 
Created On          : 
@description        : 
Test Class          : SubscriptionLineItemHandlerTest (77%)

Modification log --
Modified By         : Girikon (Rohit Dua)
Modified On         : Oct 10, 2023
@descrption         : This class is used to create billing invoices on and do prodata calculations  */
public class SubscriptionLineItemHandler{
    public static String onAfterInsert(List<Subscription_Line_Item__c> subList){
        SubscriptionWrapper subWrap= new SubscriptionWrapper();
        List<SubscriptionWrapper.LineItemWrapper> lineItems = new List<SubscriptionWrapper.LineItemWrapper>();
        list<string> subId =  new list<string>();
        Integer counter = 0;
        for(Subscription_Line_Item__c sub:subList){
            subId.add( sub.id);
            if(sub.Category__c == 'Service'){
                SubscriptionWrapper.LineItemWrapper item = new SubscriptionWrapper.LineItemWrapper();
                item.id = counter;
                item.catalogItemId = sub.CatalogItemId__c;  // 'MS-AZR-0145P';
                item.quantity = sub.Quantity__c ;
                item.billingCycle = sub.Billing_Frequency__c;
                item.termDuration = sub.Term_Duration__c;
                lineItems.add(item);
                counter++;
            }else if(sub.Category__c == 'software'){
                SubscriptionWrapper.LineItemWrapper item = new SubscriptionWrapper.LineItemWrapper();
                item.id = counter;
                item.catalogItemId =sub.CatalogItemId__c;// 'MS-AZR-0145P';
                item.quantity = sub.Quantity__c ;
                item.billingCycle = sub.Billing_Frequency__c;
                //item.termDuration = sub.Term_Duration__c;
                lineItems.add(item);
                counter++;
            }
        }
        subWrap.lineItems= lineItems;
        String jsonResponse = System.JSON.serialize(subWrap);
        //createcart(subId);
        system.debug('jsonResponse'+jsonResponse);
        return jsonResponse;
    }    
    
    /* Description: On BeforeUpdate 
*  This method created the billing invoice records based on subscription line item term duration as 'One Time' where Subscription Id was blank.
*/
    public static void createBillingInvoiceForOneTimeOnly(Map<Id,Subscription_Line_Item__c> newMap, Map<Id,Subscription_Line_Item__c> oldMap){
        List<Billing_Invoice__c> lstInvoice = new List<Billing_Invoice__c>();
        for(Subscription_Line_Item__c objNew: newMap.values()){
            //One time
            if(objNew.Term_Duration__c == 'One Time' && objNew.SubscriptionId__c != null && oldMap.get(objNew.Id).SubscriptionId__c == null){
                lstInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, false));
            }
        }
        if(!lstInvoice.isEmpty()){
            insert lstInvoice;
        }
    }
    
    /* Description: On AfterInsert 
*  This method created the billing invoice records based on subscription line item term duration and Billing freq.
*/
    public static void createBillingInvoice(List<Subscription_Line_Item__c> lstItems){
        List<Billing_Invoice__c> lstInvoice = new List<Billing_Invoice__c>();
        for(Subscription_Line_Item__c objNew: lstItems){
            //One time
            if(objNew.Term_Duration__c == 'One Time'){
                lstInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, false));
            }
            
            //P1M
            if(objNew.Term_Duration__c == 'P1M' && objNew.Billing_Frequency__c == 'Monthly'){
                lstInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, false));
            }
            //P1Y
            if(objNew.Term_Duration__c == 'P1Y'){
                if(objNew.Billing_Frequency__c == 'Monthly'){
                    for(Integer i=0; i <12; i++){
                        if(i != 0){                           
                            lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i, false)); 
                        }
                        if(i == 0){
                            lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, false));                
                        }
                    }//12  
                }
                if(objNew.Billing_Frequency__c == 'Annual'){
                    //1
                    lstInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, false));   
                }
            }
            //P3Y
            if(objNew.Term_Duration__c == 'P3Y'){
                if(objNew.Billing_Frequency__c == 'Monthly'){
                    for(Integer i=0; i <36; i++){
                        if(i != 0){
                            lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i, false)); 
                        }
                        if(i == 0){
                            lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, false));                          
                        }
                    }//36
                }
                if(objNew.Billing_Frequency__c == 'Annual'){
                    for(Integer i=0; i <3; i++){
                        if(i != 0){
                            lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i, false)); 
                        }
                        if(i == 0){
                            lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, false)); 
                        }                       
                    }//3Y
                }
                if(objNew.Billing_Frequency__c == 'Triennial'){
                    lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, false)); 
                }
            }//P3Y
            
            
        }
        if(!lstInvoice.isEmpty()){
            insert lstInvoice;
        }
    }
    
    /* Description: On Before Update
*  This method is called on before update to calcualte billing price based on below scenarios : 1. On Change of Quantity 2. on change of term duration 3. on change of Billing freq
*  4. on changed of all 3 (quantity, term duration, Billing freq).
*/
    public static void onBeforeUpdate(Map<Id,Subscription_Line_Item__c> newMap, Map<Id,Subscription_Line_Item__c> oldMap){
        List<Billing_Invoice__c> lstInvoice = new List<Billing_Invoice__c>();
        List<Billing_Invoice__c> lstUpsertInvoice = new List<Billing_Invoice__c>();
        
        
        Map<String, List<Billing_Invoice__c>> mapInvoices = new Map<String, List<Billing_Invoice__c>>();
        for(Billing_Invoice__c objIn :[Select Id, Is_Active__c, Billing_Frequency__c,Subscription_Line_Item__c,Term_Duration__c, Billing_End_Date__c,
                                       Billing_Start_Date__c,Quantity__c, Billing_Price__c, Account__c,LastModifiedDate From Billing_Invoice__c Where Subscription_Line_Item__c IN:newMap.keyset() and Billing_End_Date__c > TODAY]){
                                           String key = objIn.Term_Duration__c +'-'+ objIn.Billing_Frequency__c+'-'+objIn.Subscription_Line_Item__c;
                                           if(mapInvoices.containsKeY(key)){
                                               mapInvoices.get(key).add(objIn);
                                           }else{
                                               mapInvoices.put(key, new List<Billing_Invoice__c> {objIn});
                                           }
                                       }
        system.debug('=2222=='+mapInvoices.size()+'=='+mapInvoices);
        system.debug('=1111=='+mapInvoices.size()+'=='+mapInvoices.values().size());
        
        for(Subscription_Line_Item__c objNew: newMap.values()){             
            // Start - on change of Start date and end date
            //(objNew.Billing_Cycle_Start_Date__c != oldMap.get(objNew.Id).Billing_Cycle_Start_Date__c) || 
            if((objNew.Billing_Cycle_End_Date__c != oldMap.get(objNew.Id).Billing_Cycle_End_Date__c)){
                   //create new entries
                if(oldMap.get(objNew.Id).Billing_Cycle_Start_Date__c == null ){
                   lstUpsertInvoice.addAll(onDateChange(objNew,'new'));
                }else{
                    lstUpsertInvoice.addAll(onDateChange(objNew,'old'));
                }
               }
            //End -on change of Start date and end date
            
            //Start Qty changed
            if(objNew.Quantity__c != oldMap.get(objNew.Id).Quantity__c ){
                lstUpsertInvoice.addAll(onQuantityChange(objNew, mapInvoices, oldMap));               
            }
            //End Qty changed            
            
            //Start Term Duration changed
            if((objNew.Term_Duration__c != oldMap.get(objNew.Id).Term_Duration__c) && 
               (objNew.Billing_Frequency__c == oldMap.get(objNew.Id).Billing_Frequency__c)){
                   system.debug('=term =if='+oldMap.get(objNew.Id).Term_Duration__c+'=new='+objNew.Term_Duration__c);
                   lstUpsertInvoice.addAll(onTermDurationChange(objNew, mapInvoices, oldMap));                              
               }
            //End Term Duration changed
            
            //Start Billing Freq changed
            if((objNew.Billing_Frequency__c != oldMap.get(objNew.Id).Billing_Frequency__c) &&
               (objNew.Term_Duration__c == oldMap.get(objNew.Id).Term_Duration__c)){
                   system.debug('=Billing freq old=if='+oldMap.get(objNew.Id).Billing_Frequency__c+'=new='+objNew.Billing_Frequency__c);
                   system.debug('=Billing Freq old=if='+objNew.Term_Duration__c+'=new='+objNew.Billing_Frequency__c);  
                   lstUpsertInvoice.addAll(onBillingFreqChange(objNew, mapInvoices, oldMap));               
               }
            //End Billing Freq changed
            
            if((objNew.Term_Duration__c != oldMap.get(objNew.Id).Term_Duration__c) && 
               objNew.Billing_Frequency__c != oldMap.get(objNew.Id).Billing_Frequency__c ){
                   system.debug('term duraiion and billing freq =old=if='+oldMap.get(objNew.Id).Billing_Frequency__c+'=new='+objNew.Billing_Frequency__c);
                   system.debug('=old=if='+oldMap.get(objNew.Id).Term_Duration__c+'=new='+objNew.Term_Duration__c);
                   
                   lstUpsertInvoice.addAll(onTermBillingChange(objNew, mapInvoices, oldMap));      
               }               
        }
        
        
        system.debug('lFinal lstUpsertInvoice=='+lstUpsertInvoice.size()+'=='+lstUpsertInvoice); 
        if(!lstUpsertInvoice.isEmpty()){
            upsert lstUpsertInvoice;
        }
    }
    
    /* Description: onDateChange 
*  On Change of Start date or end date of Subscription line item
*/  
    public static List<Billing_Invoice__c> onDateChange(Subscription_Line_Item__c objNew,string recodtype){
        List<Billing_Invoice__c> lstInvoice = new List<Billing_Invoice__c>();
        //for(Subscription_Line_Item__c objNew: lstItems){
        //One time
        if(objNew.Term_Duration__c == 'One Time'){
            lstInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, true));
        }
        
        //P1M
        if(objNew.Term_Duration__c == 'P1M' && objNew.Billing_Frequency__c == 'Monthly'){
            if(recodtype == 'new'){
                           lstInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c,null , true));                
            }else{
            //countr 11 -- is used as dummy number when end date is changed in monthly case
                lstInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 11, true));}
        }
        //P1Y
        if(objNew.Term_Duration__c == 'P1Y'){
            if(objNew.Billing_Frequency__c == 'Monthly'){
                for(Integer i=0; i <12; i++){
                    if(i != 0){                           
                        lstInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,true)); 
                    }
                    if(i == 0){
                        lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, true));                
                    }
                }//12  
            }
            if(objNew.Billing_Frequency__c == 'Annual'){
                //1
                lstInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, true));   
            }
        }
        //P3Y
        if(objNew.Term_Duration__c == 'P3Y'){
            if(objNew.Billing_Frequency__c == 'Monthly'){
                for(Integer i=0; i <36; i++){
                    if(i != 0){
                        lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,true)); 
                    }
                    if(i == 0){
                        lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, true));                          
                    }
                }//36
            }
            if(objNew.Billing_Frequency__c == 'Annual'){
                for(Integer i=0; i <3; i++){
                    if(i != 0){
                        lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,true)); 
                    }
                    if(i == 0){
                        lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,true)); 
                    }                       
                }//3Y
            }
            if(objNew.Billing_Frequency__c == 'Triennial'){
                lstInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,true)); 
            }
        }//P3Y   
        //}
        return lstInvoice;
    }
    
    /* Description: On Before Update
*  On Change of Term Duration and Billing Freq onTermBillingChange
*/  
    public static List<Billing_Invoice__c> onTermBillingChange(Subscription_Line_Item__c objNew, Map<String, List<Billing_Invoice__c>> mapInvoices, Map<Id,Subscription_Line_Item__c> oldMap){
        system.debug('onTermBillingChange=='); 
        List<Billing_Invoice__c> lstUpsertInvoice = new List<Billing_Invoice__c>();
        /*P1M-Monthly --> 1 record 
P1Y-Monthly --> 1 old record active and 12 insert
P1Y-Annual -->  1 old record active and 1 insert
P3Y-Monthly --> 1 old record active and 36 insert
P3Y-Annual --> 1 old record active and 3 insert
P3Y-Triennial --> 1 old record active and 1 insert*/        
        if(oldMap.get(objNew.Id).Term_Duration__c == 'P1M' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Monthly'){
            
            if(((objNew.Term_Duration__c == 'P1Y' ||objNew.Term_Duration__c == 'P3Y') && objNew.Billing_Frequency__c == 'Monthly') ||
               ((objNew.Term_Duration__c == 'P1Y' ||objNew.Term_Duration__c == 'P3Y') && objNew.Billing_Frequency__c == 'Annual') ||
               objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Triennial'){
                   
                   String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
                   String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;
                   system.debug('key=='+key);
                   system.debug('oldKey=='+oldKey);
                   
                   if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                       for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){                  
                           if(objInv.Billing_Start_Date__c.month() == system.today().month()){
                               //update and keep this active
                               lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                              
                           }
                       }
                       system.debug('lstUpsertInvoice=for='+lstUpsertInvoice); 
                       
                   }
                   if(!mapInvoices.containsKey(key)){
                       Integer countTerm = 0;
                       if(objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Monthly'){ countTerm = 36;}
                       if (objNew.Term_Duration__c == 'P1Y' && objNew.Billing_Frequency__c == 'Monthly'){ countTerm = 12;}
                       if (objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Annual'){ countTerm = 3;}
                       if (objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Triennial'){ countTerm = 1;}
                       if (objNew.Term_Duration__c == 'P1Y' && objNew.Billing_Frequency__c == 'Annual'){ countTerm = 1;}
                       system.debug('countTerm=='+countTerm + '=='+objNew.Term_Duration__c+'=='+objNew.Billing_Frequency__c); 
                       for(Integer i=0; i <countTerm; i++){
                           if(i != 0){
                               lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,false));
                           }
                           if(i == 0){
                               lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                           }
                       }//for
                   }
               }
        }
        system.debug('lstUpsertInvoice=='+lstUpsertInvoice);
        
        /*P1Y-Monthly --> 12 record 
P1M-Monthly --> 1 old active nad 11 inactive, 1 insert  
P3Y-Monthly --> 1 old active nad 11 inactive, 36 insert 
P3Y-Annual --> 1 old active nad 11 inactive, 3 insert   
P3Y-Triennial--> 1 old active nad 11 inactive, 1 insert*/
        
        if((oldMap.get(objNew.Id).Term_Duration__c == 'P1Y' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Monthly') || 
           (oldMap.get(objNew.Id).Term_Duration__c == 'P1Y' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Annual')){
               if(((objNew.Term_Duration__c == 'P1M' ||objNew.Term_Duration__c == 'P3Y') && objNew.Billing_Frequency__c == 'Monthly') ||
                  (objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Annual') ||
                  objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Triennial'){
                      
                      String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
                      String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;
                      system.debug('key=='+key);
                      system.debug('oldKey=='+oldKey);
                      
                      if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                          for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){                  
                              if(objInv.Billing_Start_Date__c.month() == system.today().month()){
                                  //update and keep this active
                                  lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                              
                              }else {
                                  system.debug('2nd else if====billing method ==');                      
                                  lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, 0,0));
                              }
                          }
                          system.debug('lstUpsertInvoice=for='+lstUpsertInvoice); 
                      }
                      if(!mapInvoices.containsKey(key)){
                          Integer countTerm = 0;
                          if(objNew.Term_Duration__c == 'P1M' && objNew.Billing_Frequency__c == 'Monthly'){ countTerm = 1;}
                          if (objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Monthly'){ countTerm = 36;}
                          if (objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Annual'){ countTerm = 3;}
                          if (objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Triennial'){ countTerm = 1;}
                          system.debug('countTerm=='+countTerm + '=='+objNew.Term_Duration__c+'=='+objNew.Billing_Frequency__c); 
                          for(Integer i=0; i <countTerm; i++){
                              if(i != 0){
                                  lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,false));
                              }
                              if(i == 0){
                                  lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                              }
                          }//for
                          system.debug('lstUpsertInvoice=for i ='+lstUpsertInvoice); 
                      }
                      system.debug('lstUpsertInvoice=last='+lstUpsertInvoice); 
                  }
           }
        
        
        /*P3Y-Monthly -->36 records
P1M-Monthly --> 1 old active and 35 inactive, 1 insert  
P1Y-Monthly -->  1 old active and 35 inactive, 12 insert        
P1Y-Annual -->  1 old active and 35 inactive, 1 insert*/
        if((oldMap.get(objNew.Id).Term_Duration__c == 'P3Y' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Monthly') ||
           (oldMap.get(objNew.Id).Term_Duration__c == 'P3Y' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Annual') ||
           (oldMap.get(objNew.Id).Term_Duration__c == 'P3Y' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Triennial')){
               
               if(((objNew.Term_Duration__c == 'P1M' ||objNew.Term_Duration__c == 'P1Y') && objNew.Billing_Frequency__c == 'Monthly') ||
                  (objNew.Term_Duration__c == 'P1Y' && objNew.Billing_Frequency__c == 'Annual')){
                      
                      String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
                      String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;
                      system.debug('key=='+key);
                      system.debug('oldKey=='+oldKey);
                      
                      if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                          for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){                  
                              if(objInv.Billing_Start_Date__c.month() == system.today().month() && 
                                 objInv.Billing_Start_Date__c.year() == system.today().year()){
                                     //update and keep this active
                                     lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                              
                                 }else {
                                     system.debug('2nd else if====billing method ==');                      
                                     lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, 0,0));
                                 }
                          }
                          system.debug('lstUpsertInvoice=for='+lstUpsertInvoice); 
                      }
                      if(!mapInvoices.containsKey(key)){
                          Integer countTerm = 0;
                          if(objNew.Term_Duration__c == 'P1M' && objNew.Billing_Frequency__c == 'Monthly'){ countTerm = 1;}
                          if (objNew.Term_Duration__c == 'P1Y' && objNew.Billing_Frequency__c == 'Monthly'){ countTerm = 12;}
                          if (objNew.Term_Duration__c == 'P1Y' && objNew.Billing_Frequency__c == 'Annual'){ countTerm = 1;}
                          
                          system.debug('countTerm=='+countTerm + '=='+objNew.Term_Duration__c+'=='+objNew.Billing_Frequency__c); 
                          for(Integer i=0; i <countTerm; i++){
                              if(i != 0){
                                  lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i, false));
                              }
                              if(i == 0){
                                  lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0, false));
                              }
                          }//for
                          system.debug('lstUpsertInvoice=for i ='+lstUpsertInvoice); 
                      }
                      system.debug('lstUpsertInvoice=last='+lstUpsertInvoice); 
                  }
           }  
        return lstUpsertInvoice;
    }
    
    /* Description: On Before Update
*  On Change if Term Duration onTermDurationChange
*/  
    public static List<Billing_Invoice__c> onTermDurationChange(Subscription_Line_Item__c objNew, Map<String, List<Billing_Invoice__c>> mapInvoices, Map<Id,Subscription_Line_Item__c> oldMap){
        system.debug('onTermDurationChange=='); 
        
        List<Billing_Invoice__c> lstUpsertInvoice = new List<Billing_Invoice__c>();
        
        // P1M-Monthly to P1Y-Monthly OR P3Y-Monthly
        if(oldMap.get(objNew.Id).Term_Duration__c == 'P1M' && objNew.Billing_Frequency__c == 'Monthly'){
            if(objNew.Term_Duration__c == 'P1Y' || objNew.Term_Duration__c == 'P3Y'){
                //1 old record update and 12/36 new insert
                String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;//P1Y-Monthly
                String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;//P1M-Monthly
                system.debug('key=='+key);
                system.debug('oldKey=='+oldKey);
                if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                    for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){                  
                        if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                            //update and keep this active
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                              
                        }
                    }
                    system.debug('lstUpsertInvoice=for Annual=='+lstUpsertInvoice); 
                }
                if(!mapInvoices.containsKey(key)){
                    // Create 12 or 36 new records
                    Integer countTerm = 0;
                    if(objNew.Term_Duration__c == 'P3Y'){ countTerm = 36;}
                    else if (objNew.Term_Duration__c == 'P1Y'){ countTerm = 12;}
                    
                    for(Integer i=0; i <countTerm; i++){
                        if(i != 0){
                            lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,false));
                        }
                        if(i == 0){
                            lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                        }
                    }//12
                }
            }// P1Y-Monthly || P3Y-Monthly   
        }
        //P1Y-Monthly to P1M-Monthly Or P3Y-Monthly
        if(oldMap.get(objNew.Id).Term_Duration__c == 'P1Y' && objNew.Billing_Frequency__c == 'Monthly'){
            //current month old record active and other 11 false, 1 new insert //urrent month old record active and other 11 false, 36 new insert
            if(objNew.Term_Duration__c == 'P1M' || objNew.Term_Duration__c == 'P3Y'){
                String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;//P1Y-Monthly
                String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;//P1M-Monthly
                system.debug('key=='+key);
                system.debug('oldKey=='+oldKey);
                if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                    for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){                  
                        if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                            //update and keep this active
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                              
                        }else {
                            system.debug('2nd else if====billing method ==');                      
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, 0,0));
                        }
                    }
                    if(!mapInvoices.containsKey(key)){
                        if(objNew.Term_Duration__c == 'P3Y'){
                            //create new 36
                            for(Integer i=0; i <36; i++){
                                if(i != 0){
                                    lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,false));
                                }
                                if(i == 0){
                                    lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                                }
                            }                           
                        }
                        if(objNew.Term_Duration__c == 'P1M'){
                            // Create new record
                            lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                        }
                    }
                    system.debug('lstUpsertInvoice=for Annual=='+lstUpsertInvoice); 
                }
            }
        }//P1Y-Monthly to P1M-Monthly Or P3Y-Monthly
        
        //P1Y-Annual to P3Y-Annual//1 old record update and 3 new insert
        if(oldMap.get(objNew.Id).Term_Duration__c == 'P1Y' && objNew.Billing_Frequency__c == 'Annual'){
            
            if(objNew.Term_Duration__c == 'P3Y'){
                String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;//P1Y-Monthly
                String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;//P1M-Monthly
                system.debug('key=='+key);
                system.debug('oldKey=='+oldKey);
                
                if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                    for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){                  
                        if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                            //update and keep this active
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));
                        }                            
                    }
                }
                if(!mapInvoices.containsKey(key)){
                    // Create 3 new record
                    for(Integer i=0; i <3; i++){
                        if(i != 0){                           
                            lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,false)); 
                        }
                        if(i == 0){
                            lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));                
                        }
                    }                           
                    system.debug('lstUpsertInvoice=3 annual=='+lstUpsertInvoice); 
                } 
            }
            system.debug('lstUpsertInvoice=3 annual=='+lstUpsertInvoice); 
        }
        
        //P3Y-Monthly to P1M-Monthly orP1Y-Monthly
        if(oldMap.get(objNew.Id).Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Monthly'){
            if(objNew.Term_Duration__c == 'P1M' || objNew.Term_Duration__c == 'P1Y'){
                //current month old record active and other 35 false, 1 new insert
                //current month old record active and other 35 false, 12 new insert
                system.debug('lstUpsertInvoice=3 annual=='+lstUpsertInvoice);
                String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
                String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;//P1M-Monthly
                system.debug('key=='+key);
                system.debug('oldKey=='+oldKey);
                
                if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                    for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){
                        if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                            //update and keep this active
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));
                        }else {
                            system.debug('2nd else if====billing method ==');                      
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, 0,0));
                        }
                    }                   
                }
                if(!mapInvoices.containsKey(key)){
                    if(objNew.Term_Duration__c == 'P1Y'){
                        for(Integer i=0; i <12; i++){
                            if(i != 0){
                                lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i, false));
                            }
                            if(i == 0){
                                lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                            }
                        }                           
                    }
                    if(objNew.Term_Duration__c == 'P1M'){
                        // Create new record
                        lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                    }
                }
            }
            system.debug('lstUpsertInvoice=3 last=='+lstUpsertInvoice); 
        }
        //P3Y-Annual to P1Y-Annual //current month old record active and other 2 false, 1 new insert
        if(oldMap.get(objNew.Id).Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Annual'){
            if(objNew.Term_Duration__c == 'P1Y'){
                system.debug('lstUpsertInvoice=3 annual=='+lstUpsertInvoice);
                String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
                String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;//P1M-Monthly
                system.debug('key=='+key);
                system.debug('oldKey=='+oldKey);
                
                if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                    for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){
                        if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                            //update and keep this active
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));
                        }else {
                            system.debug('2nd else if====billing method ==');                      
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, 0,0));
                        }
                    }
                }
                if(!mapInvoices.containsKey(key)){
                    if(objNew.Term_Duration__c == 'P1Y'){
                        // Create new record
                        lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                    }
                }               
            }
            system.debug('lstUpsertInvoice=3 last=='+lstUpsertInvoice); 
            
        }
        system.debug('lstUpsertInvoice=term dration final=='+lstUpsertInvoice); 
        return lstUpsertInvoice;
        
    }
    
    /* Description: On Before Update
*  On Change if Billing freq onBillingFreqChange
*/
    public static List<Billing_Invoice__c> onBillingFreqChange(Subscription_Line_Item__c objNew, Map<String, List<Billing_Invoice__c>> mapInvoices, Map<Id,Subscription_Line_Item__c> oldMap){
        List<Billing_Invoice__c> lstUpsertInvoice = new List<Billing_Invoice__c>();
        
        //Case1: P1Y-Monthly to P1Y -Annualy
        if(objNew.Term_Duration__c == 'P1Y' && objNew.Billing_Frequency__c == 'Annual' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Monthly'){
            String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
            String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;
            system.debug('key=in billing method='+key);
            system.debug('oldKey in billing method=='+oldKey);
            system.debug('mapInvoices in billing method =='+mapInvoices);
            if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){
                    
                    system.debug('start date month =='+system.today().month() +'=='+objInv.Billing_Start_Date__c.month());
                    system.debug('start date year=='+system.today().year() +'=='+objInv.Billing_Start_Date__c.year());
                    
                    if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                        //update and keep this active
                        system.debug('1st if =====billing method ==');
                        
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                              
                        
                    }else {
                        system.debug('2nd else if====billing method ==');                      
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, 0,0));
                    }
                }
                system.debug('lstUpsertInvoice=for Annual=='+lstUpsertInvoice); 
                
            }
            if(!mapInvoices.containsKey(key)){
                // Create new record
                lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                system.debug('lstUpsertInvoice=in bliing monthly=='+lstUpsertInvoice); 
            }
            system.debug('lstUpsertInvoice=monthly to Annual=='+lstUpsertInvoice); 
            
        }// P1Y-Monthly to P1Y -Annualy
        
        //Case2: P1Y-Annual to P1Y-Monthly
        if(objNew.Term_Duration__c == 'P1Y' && objNew.Billing_Frequency__c == 'Monthly' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Annual'){
            String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
            String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;
            
            if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){                  
                    if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                        //update and keep this active
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                                  
                    }
                }
                system.debug('lstUpsertInvoice=Update monthly=='+lstUpsertInvoice); 
            }
            if(!mapInvoices.containsKey(key)){
                // Create 12 new records
                for(Integer i=0; i <12; i++){
                    if(i != 0){
                        lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,false));
                    }
                    if(i == 0){
                        lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                    }
                }//12
                system.debug('lstUpsertInvoic create 12 new =='+lstUpsertInvoice.size() +'=='+lstUpsertInvoice); 
            }
        }// P1Y-Annual to P1Y-Monthly
        
        //Case3: P3Y-Monthly to P3Y-Annual
        if(objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Annual' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Monthly'){
            String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
            String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;
            
            if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){                  
                    if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                        //update and keep this active
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                              
                        
                    }else {
                        system.debug('2nd else if====billing method ==');                      
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, 0,0));
                    }
                }
            }
            if(!mapInvoices.containsKey(key)){
                // Create 3 new record
                for(Integer i=0; i <3; i++){
                    if(i != 0){                           
                        lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,false)); 
                    }
                    if(i == 0){
                        lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));                
                    }
                }                           
                system.debug('lstUpsertInvoice=3 annual=='+lstUpsertInvoice); 
            }   
        }
        // P3Y-Monthly to P3Y-Annual
        
        //Case4: P3Y-Monthly to P3Y-Triennial Or P3Y-Annual to P3Y-Triennial
        if(objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Triennial' && (oldMap.get(objNew.Id).Billing_Frequency__c == 'Monthly' || oldMap.get(objNew.Id).Billing_Frequency__c == 'Annual')){
            String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
            String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;
            
            if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){                  
                    if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                        //update and keep this active
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                              
                        
                    }else {
                        system.debug('2nd else if====billing method ==');                      
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, 0,0));
                    }
                }
            }
            if(!mapInvoices.containsKey(key)){
                // Create 1 new record
                lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                system.debug('lstUpsertInvoice=Triennial=='+lstUpsertInvoice); 
            }   
        }
        // P3Y-Monthly to P3Y-Triennial or P3Y-Annual to P3Y-Triennial
        
        //Case5: P3Y-Annual to P3Y-Monthly
        if(objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Monthly' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Annual'){
            String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
            String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;
            
            if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){
                    system.debug('Annual monthly  =='+objInv.Billing_Start_Date__c.month()+ '=='+system.today().month() );                      
                    system.debug('Annual monthly  =='+objInv.Billing_Start_Date__c.year()+ '=='+system.today().year() );                      
                    
                    if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                        //update and keep this active
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                                  
                    }else {
                        system.debug('2nd else if====billing method ==');                      
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, 0,0));
                    }
                }
                system.debug('lstUpsertInvoice=Update monthly=='+lstUpsertInvoice); 
            }
            if(!mapInvoices.containsKey(key)){
                // Create 36 new records
                for(Integer i=0; i <36; i++){
                    if(i != 0){
                        lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,false));
                    }
                    if(i == 0){
                        lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                    }
                }//36
                system.debug('lstUpsertInvoic create 36 new =='+lstUpsertInvoice.size() +'=='+lstUpsertInvoice); 
            }
        }
        // P3Y-Annual to P3Y-Monthly
        
        //Case6: P3Y-Triennial to P3Y-Monthly
        if(objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Monthly' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Triennial'){
            String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
            String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;
            
            if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                
                for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){
                    system.debug('==objInv=='+objInv);
                    system.debug('========================objInv.Billing_Start_Date__c.month()====='+system.today().month()+'=='+objInv.Billing_Start_Date__c.month());
                    system.debug('========================objInv.Billing_Start_Date__c.year()====='+system.today().month()+'=='+objInv.Billing_Start_Date__c.year());
                    if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                        //update and keep this active
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                                  
                    }
                }
                system.debug('lstUpsertInvoice=Update monthly=='+lstUpsertInvoice); 
            }
            if(!mapInvoices.containsKey(key)){
                // Create 36 new records
                for(Integer i=0; i <36; i++){
                    if(i != 0){
                        lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,false));
                    }
                    if(i == 0){
                        lstUpsertInvoice.addAll(createNewRecord(objNew, objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));
                    }
                }//36
                system.debug('lstUpsertInvoic create 36 new =='+lstUpsertInvoice.size() +'=='+lstUpsertInvoice); 
            }
        }
        // P3Y-Triennial to P3Y-Monthly
        
        //Case7: P3Y-Triennial to P3Y-Annual
        if(objNew.Term_Duration__c == 'P3Y' && objNew.Billing_Frequency__c == 'Annual' && oldMap.get(objNew.Id).Billing_Frequency__c == 'Triennial'){
            String key = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
            String oldKey = oldMap.get(objNew.Id).Term_Duration__c+'-'+oldMap.get(objNew.Id).Billing_Frequency__c+'-'+objNew.Id;
            
            if(mapInvoices.containsKey(oldKey) && mapInvoices.get(oldKey) != null){
                for(Billing_Invoice__c objInv : mapInvoices.get(oldKey)){
                    system.debug('==objInv=='+objInv);
                    system.debug('========================objInv.Billing_Start_Date__c.month()====='+system.today().month()+'=='+objInv.Billing_Start_Date__c.month());
                    system.debug('========================objInv.Billing_Start_Date__c.year()====='+system.today().month()+'=='+objInv.Billing_Start_Date__c.year());                                
                    if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                        //update and keep this active
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));                                
                    }
                }
            }
            if(!mapInvoices.containsKey(key)){
                // Create 3 new record
                for(Integer i=0; i <3; i++){
                    if(i != 0){                           
                        lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, i,false)); 
                    }
                    if(i == 0){
                        lstUpsertInvoice.addAll(createNewRecord(objNew,  objNew.Term_Duration__c ,objNew.Billing_Frequency__c, 0,false));                
                    }
                }                           
                system.debug('lstUpsertInvoice=3 annual=='+lstUpsertInvoice); 
            }  
        }
        // P3Y-Triennial to P3Y-Annual
        system.debug('==Billing Freq lstUpsertInvoice='+lstUpsertInvoice.size()+'=='+lstUpsertInvoice);
        return lstUpsertInvoice;
    }
    
    /* Description: On Before Update
*  On Change if Quantity onQuantityChange
*/
    public static List<Billing_Invoice__c> onQuantityChange(Subscription_Line_Item__c objNew, Map<String, List<Billing_Invoice__c>> mapInvoices, Map<Id,Subscription_Line_Item__c> oldMap){
        List<Billing_Invoice__c> lstUpsertInvoice = new List<Billing_Invoice__c>();     
        String qtykey = objNew.Term_Duration__c+'-'+objNew.Billing_Frequency__c+'-'+objNew.Id;
        system.debug('lstUpsertInvoice=qtykey=='+qtykey);
        system.debug('lstUpsertInvoice=mapInvoices.containsKey(qtykey)=='+mapInvoices.containsKey(qtykey));
        
        if(mapInvoices != null && mapInvoices.containsKey(qtykey) && mapInvoices.get(qtykey) != null){
            for(Billing_Invoice__c objInv : mapInvoices.get(qtykey)){
                //Qty Case1: P1M-Monthly
                if(objInv.Term_Duration__c == 'P1M' && objInv.Billing_Frequency__c == 'Monthly'){
                    // Update old record
                    system.debug('oldMap.get(objNew.Id).Unit_Price__c==='+oldMap.get(objNew.Id).Unit_Price__c);
                    system.debug('objNew.Billing_Cycle_Start_Date__c==='+objNew.Billing_Cycle_Start_Date__c);
                    system.debug('objNew.Billing_Cycle_Start_Date__c=='+Date.valueOf(objInv.LastModifiedDate) +'=='+system.today());

                    // Update and set record to Inactive if record gets modified on same day
                    if(objNew.Billing_Cycle_Start_Date__c == system.today() && Date.valueOf(objNew.LastModifiedDate) == system.today()){
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, oldMap.get(objNew.Id).Unit_Price__c,0));                 
                    }else{
                         lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));
                    }
                    
                    //Create a new record
                    lstUpsertInvoice.addAll(createNewRecord(objNew, objInv.Term_Duration__c ,objInv.Billing_Frequency__c, 0, true));
                    system.debug('lstUpsertInvoice=monthly=='+lstUpsertInvoice);
                }//P1M-Monthly 
                
                //Qty Case2: P1Y-Monthly
                if(objInv.Term_Duration__c == 'P1Y' && objInv.Billing_Frequency__c == 'Monthly'){
                    if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){ //11 == 11
                        // Update and set record to Inactive if record gets modified on same day
                        system.debug('objNew.Billing_Cycle_Start_Date__c==='+objNew.Billing_Cycle_Start_Date__c);
                        system.debug('objNew.Billing_Cycle_Start_Date__c=='+Date.valueOf(objNew.LastModifiedDate) +'=='+system.today());

                        if(objNew.Billing_Cycle_Start_Date__c == system.today() && Date.valueOf(objNew.LastModifiedDate) == system.today()){
                            system.debug('===inside if ====');
                            
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, oldMap.get(objNew.Id).Unit_Price__c,0));                 
                        }else{
                             lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));
                        }

                        //Create a new record
                        lstUpsertInvoice.addAll(createNewRecord(objNew, objInv.Term_Duration__c ,objInv.Billing_Frequency__c, 0,true));                              
                    }else {
                        system.debug('2nd else if====billing method ==');                      
                        lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c, objNew.Quantity__c));
                    }
                }//P1M-Monthly
                
                //Qty Case3: P1Y-Annual
                if(objInv.Term_Duration__c == 'P1Y' && objInv.Billing_Frequency__c == 'Annual'){
                    if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                        // Update and set record to Inactive if record gets modified on same day
                        if(objNew.Billing_Cycle_Start_Date__c == system.today() && Date.valueOf(objNew.LastModifiedDate) == system.today()){
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, oldMap.get(objNew.Id).Unit_Price__c,0));                 
                        }else{
                             lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));
                        }
                      
                        //Create a new record
                        lstUpsertInvoice.addAll(createNewRecord(objNew, objInv.Term_Duration__c ,objInv.Billing_Frequency__c, 0,true));
                    }
                }//P1Y-Annual
                
                //P3Y
                if(objInv.Term_Duration__c == 'P3Y'){
                    //Qty Case4: P3Y-Monthly
                    if(objInv.Billing_Frequency__c == 'Monthly'){
                        if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                            // Update and set record to Inactive if record gets modified on same day
                            if(objNew.Billing_Cycle_Start_Date__c == system.today() && Date.valueOf(objNew.LastModifiedDate) == system.today()){
                                lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, oldMap.get(objNew.Id).Unit_Price__c,0));                 
                            }else{
                                 lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));
                            }
                            //Create a new record
                            lstUpsertInvoice.addAll(createNewRecord(objNew, objInv.Term_Duration__c ,objInv.Billing_Frequency__c, 0,true));
                        }else {
                            system.debug('2nd else if====billing method ==');                      
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c, objNew.Quantity__c));
                        }
                        
                    }//P3Y-Monthly
                    
                    //Qty Case5: P3Y-Annual
                    if(objInv.Billing_Frequency__c == 'Annual'){//2023-2024, 24-25, 25-26
                        if(objInv.Billing_Start_Date__c.month() == system.today().month() && objInv.Billing_Start_Date__c.year() == system.today().year()){
                            // Update and set record to Inactive if record gets modified on same day
                            if(objNew.Billing_Cycle_Start_Date__c == system.today() && Date.valueOf(objNew.LastModifiedDate) == system.today()){
                                lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, oldMap.get(objNew.Id).Unit_Price__c,0));                 
                            }else{
                                 lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));
                            }
                            system.debug('lstUpsertInvoice=monthly=='+lstUpsertInvoice); 
                            //Create a new record
                            lstUpsertInvoice.addAll(createNewRecord(objNew, objInv.Term_Duration__c ,objInv.Billing_Frequency__c, 0,true));
                        }else {
                            system.debug('2nd else if====billing method ==');                      
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c, objNew.Quantity__c));
                        }
                    }//P3Y-Annual
                    
                    //Qty Case6: P3Y-Annual
                    if(objInv.Billing_Frequency__c == 'Triennial'){
                        // Update and set record to Inactive if record gets modified on same day
                        if(objNew.Billing_Cycle_Start_Date__c == system.today() && Date.valueOf(objNew.LastModifiedDate) == system.today()){
                            lstUpsertInvoice.addAll(updateOldRecorD(objInv, false, oldMap.get(objNew.Id).Unit_Price__c,0));                 
                        }else{
                             lstUpsertInvoice.addAll(updateOldRecorD(objInv, true, oldMap.get(objNew.Id).Unit_Price__c,0));
                        }
                        //Create a new record
                        lstUpsertInvoice.addAll(createNewRecord(objNew, objInv.Term_Duration__c ,objInv.Billing_Frequency__c, 0,true));
                    }//P3Y-Annual
                    
                }//P3Y
                
            }
        }
        system.debug('==Qty lstUpsertInvoice='+lstUpsertInvoice.size()+'=='+lstUpsertInvoice);
        return lstUpsertInvoice;
    }
    
    
    /* Description: Common method to update Biiling Invoice records 
*/    
    public static List<Billing_Invoice__c> updateOldRecorD(Billing_Invoice__c objBillInvoice, Boolean isActive, Decimal unitOldPrice, Decimal quantity){
        String termDuration = objBillInvoice.Term_Duration__c;
        String billingFreq = objBillInvoice.Billing_Frequency__c;
        
        List<Billing_Invoice__c> lstUpdatEBiiling = new List<Billing_Invoice__c>();
        Billing_Invoice__c objInvoiceold = new Billing_Invoice__c();
        objInvoiceold.Id = objBillInvoice.Id;
        objInvoiceold.Is_Active__c = isActive;
        objInvoiceold.Billing_Start_Date__c = objBillInvoice.Billing_Start_Date__c;
        if(quantity != 0){
            objInvoiceold.Quantity__c = quantity;
            objInvoiceold.Billing_End_Date__c = objBillInvoice.Billing_End_Date__c;
            
        }else{
            objInvoiceold.Quantity__c = objBillInvoice.Quantity__c;
            objInvoiceold.Billing_End_Date__c = system.today();
            if(!isActive){
                objInvoiceold.Billing_End_Date__c = system.today();             
            }
        }
        
        system.debug('==========unitOldPrice==='+unitOldPrice);
        Integer numberDays = date.daysInMonth(objInvoiceold.Billing_Start_Date__c.year(), objBillInvoice.Billing_Start_Date__c.month());
        
        if(termDuration == 'P1M' && billingFreq == 'Monthly'){
            Decimal billingDays  = 0;
            if(objInvoiceold.Billing_Start_Date__c < objInvoiceold.Billing_End_Date__c){
                billingDays = objInvoiceold.Billing_Start_Date__c.daysBetween(objInvoiceold.Billing_End_Date__c)+1;
            }else if(objInvoiceold.Billing_Start_Date__c > objInvoiceold.Billing_End_Date__c){
                billingDays = objInvoiceold.Billing_End_Date__c.daysBetween(objInvoiceold.Billing_Start_Date__c)+1;                   
            }else{
                billingDays = 1;
            }
            system.debug('numberDays==='+numberDays+'=billingDays='+billingDays);                       
            objInvoiceold.Billing_Price__c = (objInvoiceold.Quantity__c *billingDays *(unitOldPrice/numberDays)).setScale(2);
        }
        
        if(termDuration == 'P1Y' && billingFreq == 'Monthly'){ 
            Decimal billingDays  = 0;
            if(objInvoiceold.Billing_Start_Date__c < objInvoiceold.Billing_End_Date__c){
                billingDays = objInvoiceold.Billing_Start_Date__c.daysBetween(objInvoiceold.Billing_End_Date__c)+1;
            }else if(objInvoiceold.Billing_Start_Date__c > objInvoiceold.Billing_End_Date__c){
                billingDays = objInvoiceold.Billing_End_Date__c.daysBetween(objInvoiceold.Billing_Start_Date__c)+1;                   
            }else{
                billingDays = 1;
            }           
            
            if(unitOldPrice!= null){objInvoiceold.Billing_Price__c = (objInvoiceold.Quantity__c *billingDays*((unitOldPrice/12)/numberDays)).setScale(2);}
        }
        
        if(termDuration == 'P1Y' && billingFreq == 'Annual'){  
            Decimal billingDays  = 0;
            if(objInvoiceold.Billing_Start_Date__c < objInvoiceold.Billing_End_Date__c){
                billingDays = objInvoiceold.Billing_Start_Date__c.daysBetween(objInvoiceold.Billing_End_Date__c)+1;
            }else if(objInvoiceold.Billing_Start_Date__c > objInvoiceold.Billing_End_Date__c){
                billingDays = objInvoiceold.Billing_End_Date__c.daysBetween(objInvoiceold.Billing_Start_Date__c)+1;                   
            }else{
                billingDays = 1;
            } 
            objInvoiceold.Billing_Price__c = (objInvoiceold.Quantity__c* (unitOldPrice)).setScale(2);
        }
        if(termDuration == 'P3Y'){
            if(billingFreq == 'Monthly'){
                Decimal billingDays  = 0;
                if(objInvoiceold.Billing_Start_Date__c < objInvoiceold.Billing_End_Date__c){
                    billingDays = objInvoiceold.Billing_Start_Date__c.daysBetween(objInvoiceold.Billing_End_Date__c)+1;
                }else if(objInvoiceold.Billing_Start_Date__c > objInvoiceold.Billing_End_Date__c){
                    billingDays = objInvoiceold.Billing_End_Date__c.daysBetween(objInvoiceold.Billing_Start_Date__c)+1;                   
                }else{
                    billingDays = 1;
                }               
                objInvoiceold.Billing_Price__c = (objInvoiceold.Quantity__c *billingDays*((unitOldPrice/36)/numberDays)).setScale(2);
            }
            if(billingFreq == 'Annual'){
                Integer billingDays  = 0;
                if(objInvoiceold.Billing_Start_Date__c < objInvoiceold.Billing_End_Date__c){
                    billingDays = objInvoiceold.Billing_Start_Date__c.daysBetween(objInvoiceold.Billing_End_Date__c)+1;
                }else if(objInvoiceold.Billing_Start_Date__c > objInvoiceold.Billing_End_Date__c){
                    billingDays = objInvoiceold.Billing_End_Date__c.daysBetween(objInvoiceold.Billing_Start_Date__c)+1;                   
                }else{
                    billingDays = 1;
                }
                system.debug('billingDays==='+billingDays);
                objInvoiceold.Billing_Price__c = (objInvoiceold.Quantity__c*((unitOldPrice/3))).setScale(2);
                
            }
            if(billingFreq == 'Triennial'){
                Decimal billingDays  = 0;
                if(objInvoiceold.Billing_Start_Date__c < objInvoiceold.Billing_End_Date__c){
                    billingDays = objInvoiceold.Billing_Start_Date__c.daysBetween(objInvoiceold.Billing_End_Date__c)+1;
                }else if(objInvoiceold.Billing_Start_Date__c > objInvoiceold.Billing_End_Date__c){
                    billingDays = objInvoiceold.Billing_End_Date__c.daysBetween(objInvoiceold.Billing_Start_Date__c)+1;                   
                }else{
                    billingDays = 1;
                }               
                system.debug('=billingDays==='+billingDays);         
                objInvoiceold.Billing_Price__c = (objInvoiceold.Quantity__c*((unitOldPrice))).setScale(2);
            }                       
        }
        
        lstUpdatEBiiling.add(objInvoiceold);
        system.debug('lstUpdatEBiiling=in Update method=='+lstUpdatEBiiling);
        
        return lstUpdatEBiiling;
    }
    
    /* Description: Common method to create Biiling Invoice records 
*/    
    public static List<Billing_Invoice__c>  createNewRecord(Subscription_Line_Item__c objNew, String termDuration, 
                                                            String billingFreq, Integer counterp, boolean qtychanged){
        
        List<Billing_Invoice__c> lstInsertBiiling = new List<Billing_Invoice__c>();
        Billing_Invoice__c objInvoiceNew = new Billing_Invoice__c();
        objInvoiceNew.Subscription_Line_Item__c = objNew.Id;
        objInvoiceNew.Quantity__c = objNew.Quantity__c;
        if(qtychanged){objInvoiceNew.Billing_Start_Date__c = system.today();                                                      
        }else{
            objInvoiceNew.Billing_Start_Date__c = objNew.Billing_Cycle_Start_Date__c;  
        }                                                    
        
        objInvoiceNew.Term_Duration__c = termDuration;
        objInvoiceNew.Billing_Frequency__c = billingFreq;
        objInvoiceNew.Is_Active__c = true;
        objInvoiceNew.Account__c = objNew.Account__c;
        
        if(termDuration == 'One Time'){
            objInvoiceNew.Billing_End_Date__c = objNew.Billing_Cycle_End_Date__c;  
            if(objNew.Unit_Price__c !=  null){
                objInvoiceNew.Billing_Price__c = objNew.Quantity__c *(objNew.Unit_Price__c).setScale(2);}
        }
        
        if(termDuration == 'P1M' && billingFreq == 'Monthly'){
            //counterp = 11 is used as dummy counter, on chnage of date in case of monthly case Billing end date shoudl be same as subscription line billing end date 
            if(counterp == 11){
                objInvoiceNew.Billing_End_Date__c = objNew.Billing_Cycle_End_Date__c;
                objInvoiceNew.Billing_Start_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth();  
            }else{
                objInvoiceNew.Billing_End_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth().addMonths(1).addDays(-1);
            }
            system.debug('=========objInvoiceNew.Billing_End_Date__c=='+objInvoiceNew.Billing_End_Date__c);
            //objInvoiceNew.Billing_End_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth().addMonths(1).addDays(-1);
            Integer numberDays = date.daysInMonth(objInvoiceNew.Billing_Start_Date__c.year(), objInvoiceNew.Billing_Start_Date__c.month());
            system.debug('numberDays==='+numberDays);             
            Decimal billingDays = objNew.Billing_Cycle_Start_Date__c.daysBetween(objInvoiceNew.Billing_End_Date__c)+1;
            if(objNew.Unit_Price__c !=  null){            
                objInvoiceNew.Billing_Price__c = (objNew.Quantity__c *billingDays *(objNew.Unit_Price__c/numberDays)).setScale(2);
            }
        }
        
        if(termDuration == 'P1Y' && billingFreq == 'Monthly'){ 
        system.debug('qtychanged==='+qtychanged+'=='+counterp);             

            if(qtychanged){
                if(counterp ==0){
                objInvoiceNew.Billing_Start_Date__c = system.today();
                }
                else{  
                objInvoiceNew.Billing_Start_Date__c = system.today().toStartOfMonth().addMonths(counterp);//objNew.Billing_Cycle_Start_Date__c
                }
                objInvoiceNew.Billing_End_Date__c = system.today().toStartOfMonth().addMonths(counterp+1).addDays(-1);
            }
            else{
                if(counterp ==0){
                objInvoiceNew.Billing_Start_Date__c = objNew.Billing_Cycle_Start_Date__c;               
                }else{
                objInvoiceNew.Billing_Start_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth().addMonths(counterp);
                }

                objInvoiceNew.Billing_End_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth().addMonths(counterp+1).addDays(-1);
            }
            system.debug('objNew.Billing_Cycle_Start_Date__c==='+objNew.Billing_Cycle_Start_Date__c);
            system.debug('objInvoiceNew.Billing_Start_Date__c==='+objInvoiceNew.Billing_Start_Date__c);
          
            //objInvoiceNew.Billing_End_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth().addMonths(counterp+1).addDays(-1);
            system.debug('objInvoiceNew.Billing_End_Date__c==='+objInvoiceNew.Billing_End_Date__c);

            Integer numberDays = date.daysInMonth(objInvoiceNew.Billing_Start_Date__c.year(), objInvoiceNew.Billing_Start_Date__c.month());
            system.debug('numberDays==='+numberDays);                
            Decimal billingDays = objInvoiceNew.Billing_Start_Date__c.daysBetween(objInvoiceNew.Billing_End_Date__c)+1;  
            if(objNew.Unit_Price__c !=  null){
                objInvoiceNew.Billing_Price__c = (objNew.Quantity__c *billingDays*((objNew.Unit_Price__c/12)/numberDays)).setScale(2);
            }
            system.debug('=counterp billingDays='+counterp +'=='+billingDays);
            system.debug('=numberDays='+numberDays);
            system.debug('=objNew.Unit_Price__c='+objNew.Unit_Price__c);
        }       
        
        if(termDuration == 'P1Y' && billingFreq == 'Annual'){
            
            objInvoiceNew.Billing_End_Date__c = objNew.Billing_Cycle_Start_Date__c.addYears(1).toStartOfMonth().addDays(-1);
            Integer numberDays = date.daysInMonth(objInvoiceNew.Billing_Start_Date__c.year(), objInvoiceNew.Billing_Start_Date__c.month());
            Integer daysinyear = objInvoiceNew.Billing_Start_Date__c.daysBetween(  objNew.Billing_Cycle_Start_Date__c.addYears(1));
            system.debug('objInvoiceNew.Billing_Start_Date__c.addmonths(1).adddays(-1)' + objInvoiceNew.Billing_Start_Date__c.addmonths(1).toStartOfMonth().adddays(-1));
            Integer billingDays = objInvoiceNew.Billing_Start_Date__c.daysBetween(objInvoiceNew.Billing_Start_Date__c.addmonths(1).toStartOfMonth().adddays(-1))+1;
            system.debug('billingDays==='+numberDays);
            system.debug('billingDays==='+billingDays);
            if(objNew.Unit_Price__c !=  null){
                decimal currentmonthRate =  billingDays * ( (objNew.Quantity__c *((objNew.Unit_Price__c/12)))/numberDays).setScale(2);
                decimal  monthValue = (objNew.Quantity__c *11*((objNew.Unit_Price__c/12))).setScale(2);
                objInvoiceNew.Billing_Price__c  = (currentmonthRate + monthValue);}
        }
        if(termDuration == 'P3Y'){
      
            if(billingFreq == 'Monthly'){
                if(qtychanged){
                    if(counterp == 0){
                        objInvoiceNew.Billing_Start_Date__c = system.today();
                    }
                    else{  
                        objInvoiceNew.Billing_Start_Date__c = system.today().toStartOfMonth().addMonths(counterp);//objNew.Billing_Cycle_Start_Date__c
                    }
                    objInvoiceNew.Billing_End_Date__c = system.today().toStartOfMonth().addMonths(counterp+1).addDays(-1);
                }
                else{
                    if(counterp == 0){
                    objInvoiceNew.Billing_Start_Date__c = objNew.Billing_Cycle_Start_Date__c;                                   
                    }else{
                    objInvoiceNew.Billing_Start_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth().addMonths(counterp);//objNew.Billing_Cycle_Start_Date__c
                    }
                    objInvoiceNew.Billing_End_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth().addMonths(counterp+1).addDays(-1);

                }
                //objInvoiceNew.Billing_End_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth().addMonths(counterp+1).addDays(-1);
                Integer numberDays = date.daysInMonth(objInvoiceNew.Billing_Start_Date__c.year(), objInvoiceNew.Billing_Start_Date__c.month());
                system.debug('numberDays==='+numberDays); 
                Integer billingDays = objInvoiceNew.Billing_Start_Date__c.daysBetween(objInvoiceNew.Billing_End_Date__c)+1;
                system.debug('billingDays==='+billingDays);
                if(objNew.Unit_Price__c !=  null){
                    objInvoiceNew.Billing_Price__c = (objNew.Quantity__c *billingDays*((objNew.Unit_Price__c/36)/numberDays)).setScale(2);
                }
                
            }
            if(billingFreq == 'Annual'){
                objInvoiceNew.Billing_End_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth().addYears(counterp+1).toStartOfMonth().addDays(-1);
                if(counterp ==0){
                    //Integer daysinyear = Date.isLeapYear(objInvoiceNew.Billing_Start_Date__c.year()) ? 366 : 365;
                    objInvoiceNew.Billing_Start_Date__c = system.today();//objNew.Billing_Cycle_Start_Date__c;     
                    Integer numberDays = date.daysInMonth(objInvoiceNew.Billing_Start_Date__c.year(), objInvoiceNew.Billing_Start_Date__c.month());
                    Integer daysinyear = objInvoiceNew.Billing_Start_Date__c.daysBetween(  objNew.Billing_Cycle_Start_Date__c.addYears(1));
                    system.debug('objInvoiceNew.Billing_Start_Date__c.addmonths(1).adddays(-1)' + objInvoiceNew.Billing_Start_Date__c.addmonths(1).toStartOfMonth().adddays(-1));
                    Integer billingDays = objInvoiceNew.Billing_Start_Date__c.daysBetween(objInvoiceNew.Billing_Start_Date__c.addmonths(1).toStartOfMonth().adddays(-1))+1;
                    system.debug('billingDays==='+numberDays);
                    system.debug('billingDays==='+billingDays);
                    if(objNew.Unit_Price__c !=  null){
                        Decimal currentmonthRate =  billingDays * ( (objNew.Quantity__c *((objNew.Unit_Price__c/36)))/numberDays).setScale(2);
                        decimal  monthValue = (objNew.Quantity__c *11*((objNew.Unit_Price__c/36))).setScale(2);
                        objInvoiceNew.Billing_Price__c  = (currentmonthRate + monthValue);
                    }
                }else{
                    if(qtychanged){ 
                        objInvoiceNew.Billing_Start_Date__c = system.today().toStartOfMonth().addYears(counterp);//objNew.Billing_Cycle_Start_Date__c
                    }else{
                        objInvoiceNew.Billing_Start_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth().addYears(counterp);
                    }
                    if(objNew.Unit_Price__c !=  null){
                        objInvoiceNew.Billing_Price__c = (objNew.Quantity__c*((objNew.Unit_Price__c/3))).setScale(2);
                    }
                }
                
            }
            if(billingFreq == 'Triennial'){
                objInvoiceNew.Billing_End_Date__c = objNew.Billing_Cycle_Start_Date__c.addYears(3).toStartOfMonth().addDays(-1);
                Double totalTriValue;
                for(Integer i=0;i<=2 ;i++ ){
                    if(i== 0){
                        Integer numberDays = date.daysInMonth(objInvoiceNew.Billing_Start_Date__c.year(), objInvoiceNew.Billing_Start_Date__c.month());
                        Integer daysinyear = objInvoiceNew.Billing_Start_Date__c.daysBetween(  objNew.Billing_Cycle_Start_Date__c.addYears(1));
                        system.debug('objInvoiceNew.Billing_Start_Date__c.addmonths(1).adddays(-1)' + objInvoiceNew.Billing_Start_Date__c.addmonths(1).toStartOfMonth().adddays(-1));
                        Integer billingDays = objInvoiceNew.Billing_Start_Date__c.daysBetween(objInvoiceNew.Billing_Start_Date__c.addmonths(1).toStartOfMonth().adddays(-1))+1;
                        system.debug('billingDays==='+numberDays);
                        system.debug('billingDays==='+billingDays);
                        if(objNew.Unit_Price__c !=  null){
                            Decimal currentmonthRate =  billingDays * ( (objNew.Quantity__c *((objNew.Unit_Price__c/36)))/numberDays).setScale(2);
                            Decimal  monthValue = (objNew.Quantity__c *11*((objNew.Unit_Price__c/36))).setScale(2);
                            totalTriValue = (currentmonthRate + monthValue);
                        }
                    }
                    else{
                        //objInvoiceNew.Billing_Start_Date__c = objNew.Billing_Cycle_Start_Date__c.toStartOfMonth().addYears(counterp);
                        if(objNew.Unit_Price__c !=  null){
                            totalTriValue += objNew.Quantity__c*((objNew.Unit_Price__c/3)).setScale(2);
                        }
                    }
                }
                system.debug('objInvoiceNew.Billing_Start_Date__c==='+objInvoiceNew.Billing_Start_Date__c);
                system.debug('objInvoiceNew.Billing_End_Date__c==='+objInvoiceNew.Billing_End_Date__c);
                
                objInvoiceNew.Billing_Price__c = totalTriValue;
            }                       
        }
        lstInsertBiiling.add(objInvoiceNew);                        
        return lstInsertBiiling;
        
    }
    
    public static void cancelUpdate(Map<Id,Subscription_Line_Item__c> newMap, Map<Id,Subscription_Line_Item__c> oldMap){
        set<id> sList = new set<id>();
        date todyDate = date.today();
        for(Subscription_Line_Item__c  s: newMap.values()){
            if(s.Status__c != oldMap.get(s.id).Status__c &&  s.Status__c == 'Deleted' && s.Billing_Cycle_End_Date__c != todyDate){sList.add(s.id);
            }
        }
        list<Billing_Invoice__c>  blist = new list<Billing_Invoice__c>();
        for(Billing_Invoice__c b: [select id,Is_Active__c from Billing_Invoice__c where Subscription_Line_Item__c=:sList ]){b.Is_Active__c = false; blist.add(b); }
        update blist;
    }
    
    
}