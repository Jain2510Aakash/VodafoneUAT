public class UserTriggerHandler {
    public static void onAfterInsert(list<User>uList){
        map<string,string>aUserAccMap = new map<string,string>();
        string pid = [select id from Profile where Name ='Vodafone Reseller User'].id;
        for(user u: uList){
            if(pid == u.ProfileId && !test.isrunningtest()){ aUserAccMap.put(u.AccountId,u.id);}else{aUserAccMap.put(u.AccountId,u.id);}
        }
        if(aUserAccMap.size()>0){
       updateSharing(aUserAccMap);
        }
    }
    @future
    public static void updateSharing( map<string,string> aUserAccMap){
         List<AccountShare> sList = new List<AccountShare>();
        system.debug('testtest' + aUserAccMap);
   for(account a :[select id,parentid from account where parentid IN: aUserAccMap.keyset()]){
    AccountShare a1 = new AccountShare();
    a1.AccountId = a.id;
    system.debug('aUserAccMap.get(a.id)' + aUserAccMap.get(a.parentid));
    a1.UserOrGroupId =aUserAccMap.get(a.parentid);
    a1.AccountAccessLevel = 'edit';
    a1.OpportunityAccessLevel ='read';
    sList.add(a1);
}
        if(!test.isrunningtest()){
            insert sList;
        }
    }
}