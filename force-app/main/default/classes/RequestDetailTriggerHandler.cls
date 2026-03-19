/*
* Created By: RK	
* Date : 2023
* Test Class : Completed .
* Test Class Name :RequestDetailTriggerHandlerTest,TestHelper 
* Description: 
* Last ModifiedDate : 26-12-2023
*/
public class RequestDetailTriggerHandler 
{
    public static boolean runsuccess = true;
    public static void insertMSISDN(list<Request_Detail__c> newList,map<id,Request_Detail__c>oldMap)
    {
        List<MSISDN__c>  msisdnUpdatableList=New List<MSISDN__c>();
        Set<string> rSet = new Set<string>();
        string banId;
        for(Request_Detail__c obj : newList )
        {            
            system.debug('obj.MSISDN__c' + obj.MSISDN__c);
            if((obj.Id==null && obj.MSISDN__c != null && obj.MSISDN_Lookup__c==null) || (obj.Id!=null && obj.MSISDN__c != null && obj.MSISDN_Lookup__c==null && obj.MSISDN__c!=oldMap.get(obj.Id).MSISDN__c))
            {
                rSet.add(obj.MSISDN__c);
                banId=obj.BanId__c;
            }
        }
        List<MSISDN__c> msidlList=[select Id,Name from MSISDN__c where name IN :rSet];
        if(!rSet.isEmpty())
        {          
            map<string,string> msidnMap=new  map<string,string> ();
            for(MSISDN__c obj:msidlList)
            {
                msidnMap.put(obj.Name,obj.Id);
            }//BanId__c
			List<MSISDN__c> msisdnInsertableList=new List<MSISDN__c>();
            if(!string.isBlank(banId))
            {
                for(string obj:rSet)
                {
                    if(!msidnMap.containsKey(obj))
                    {
                        MSISDN__c mObj=new MSISDN__c();
                        mObj.BAN__c=banId;
                        mObj.Name=obj;
                        msisdnInsertableList.add(mObj);
                    }
                }
				if(!msisdnInsertableList.isEmpty())
                {
                    database.insert(msisdnInsertableList);
                    for(MSISDN__c obj:msisdnInsertableList)
                    {
                        msidnMap.put(obj.Name,obj.Id);
                    }
                }
            }
           
            for(Request_Detail__c obj : newList)
            {
                system.debug('obj.msidlList' + msidlList);
                if(msidnMap!=null && obj.MSISDN__c != null && obj.MSISDN_Lookup__c==null && msidnMap.containsKey(obj.MSISDN__c))
                {
                    system.debug('obj.msidlList' + msidnMap);
                    obj.MSISDN_Lookup__c =  msidnMap.get(obj.MSISDN__c);
                    system.debug('obj.msidlList' + msidnMap);
                }
                if(!string.isBlank(obj.User_Name__c) && !string.isBlank(obj.MSISDN_Lookup__c))
                {
                    MSISDN__c msisdnObj=new MSISDN__c();
                    msisdnObj.Id=obj.MSISDN_Lookup__c;
                    msisdnObj.User_Name__c=obj.User_Name__c;
                    msisdnUpdatableList.add(msisdnObj);
                }
            } 
            if(!msisdnUpdatableList.isEmpty())
            {
                database.update(msisdnUpdatableList);
            }
        }       
    }
    public static void updateMSISDN(map<id,Request_Detail__c>oldmap , map<id,Request_Detail__c>newmap)
    {
        List<Request_Detail__c> rcdList = new List<Request_Detail__c>();
        for(Request_Detail__c obj: newmap.values())
        {
            if(obj.Connection_Completed__c &&  oldmap.get(obj.id).Connection_Completed__c != obj.Connection_Completed__c && obj.MSISDN_Lookup__c!=null ){
                rcdList.add(obj);
            }
        }
        system.debug('msidnSetmsidnSet' + rcdList.isEmpty());
        if(!rcdList.isEmpty())
        {
            String gsRecordTypeIDICTCon = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByDeveloperName().get('Connection_ICT').getRecordTypeId();
            String gsRecordTypeIDMobCon = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByDeveloperName().get('New_Connection_Voice_Data').getRecordTypeId();
            String gsRecordTypeIDDis = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByDeveloperName().get('Disconnection_Detail').getRecordTypeId();
            list<MSISDN__c> mList =  new list<MSISDN__c>();
            for(Request_Detail__c obj:rcdList)
            {               
                MSISDN__c mObj=new MSISDN__c();
                mObj.Id=obj.MSISDN_Lookup__c;
                if(obj.RecordTypeId==gsRecordTypeIDICTCon || obj.RecordTypeId==gsRecordTypeIDMobCon)
                {                    
                    mObj.Status__c = 'Activated';  
                    mList.add(mObj);
                }
                else if(obj.RecordTypeId==gsRecordTypeIDDis)
                {
                    mObj.Status__c = 'Deactivated'; 
                    mList.add(mObj);
                }                
            }
            system.debug('mListmList' + mList);
            if(!mList.isEmpty())
            {
                update mList; 
            }	
        }
    }
    public static void calculateTotalSubsisdyAmount(list<Request_Detail__c> newList,map<id,Request_Detail__c>oldMap)
    {
        String gsRecordTypeID = Schema.SObjectType.Request_Detail__c.getRecordTypeInfosByDeveloperName().get('Subsidy_Drawdown_Detail').getRecordTypeId();
        List<Request_Detail__c> updatableList=new List<Request_Detail__c>();         
        list<Request_Detail__c> rdLis = new list<Request_Detail__c>(); 
        map<string, list<Request_Detail__c>> mapRequestDetail = new map<string, list<Request_Detail__c> >();
        
        Set<Id> requestSet=new Set<Id>();
        for(Request_Detail__c obj : newList )
        {
            if(obj.RecordTypeId == gsRecordTypeID && ((oldMap==null && obj.Equipment_Retail_Amount__c!=null && obj.Equipment_Retail_Amount__c>0)
              || (oldMap!=null && ((obj.Equipment_Retail_Amount__c!=null && obj.Equipment_Retail_Amount__c>0 && obj.Equipment_Retail_Amount__c!=oldMap.get(obj.Id).Equipment_Retail_Amount__c) || obj.Subsidy_Amount__c!=oldMap.get(obj.Id).Subsidy_Amount__c))))
            {
                requestSet.add(obj.Request__c);
            }
        }
        if(requestSet.size()>0)
        {
            Map<Id,Decimal> requestMap=New Map<Id,Decimal> (); 
            List<Request__c> reqList=[SELECT Id,Remaining_Amount__c,Total_Subsidy__c,Subsidy_Balance__c,(SELECT Id,Equipment_Retail_Amount__c,Subsidy_Amount__c,Cash_Amount__c FROM Request_Details__r)  FROM Request__c WHERE Id IN :requestSet AND Total_Subsidy__c>0];
            for(Request__c reObj:reqList)
            {
                if(!reObj.Request_Details__r.isEmpty())
                {
                    Decimal totalAmount=reObj.Total_Subsidy__c;   
                    for(Request_Detail__c obj: reObj.Request_Details__r)
                    {                  
                        obj.Equipment_Retail_Amount__c=obj.Equipment_Retail_Amount__c==null?0:obj.Equipment_Retail_Amount__c;
                        system.debug('totalAmount'+totalAmount);
                        if(obj.Equipment_Retail_Amount__c >0 && obj.Equipment_Retail_Amount__c<=totalAmount)
                        {
                            obj.Subsidy_Amount__c=obj.Equipment_Retail_Amount__c;
                            totalAmount=totalAmount-obj.Equipment_Retail_Amount__c;
                        }
                        else if(obj.Equipment_Retail_Amount__c >0  && obj.Equipment_Retail_Amount__c>totalAmount)
                        {
                            obj.Subsidy_Amount__c=totalAmount;
                            totalAmount=0;
                        }
                        else
                        {
                            obj.Subsidy_Amount__c=0;
                        }
                        obj.Cash_Amount__c=obj.Equipment_Retail_Amount__c- obj.Subsidy_Amount__c;   
                        system.debug('Girikon');
                        updatableList.add(obj);                  
                    }
                }
            }                    
        }
        if(updatableList.size()>0)
        {
            database.update(updatableList);
        }
    }
}