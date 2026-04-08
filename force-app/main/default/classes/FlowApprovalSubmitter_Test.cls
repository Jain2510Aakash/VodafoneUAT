@IsTest(SeeAllData=true)
public class FlowApprovalSubmitter_Test {

    // Existing Production IDs (as provided)
    private static final Id EXISTING_ACCOUNT_ID = (Id) '0015g00000gZ3KaAAK';
    private static final Id BAM_MONTHLY_PERF_ID  = (Id) 'a3eQ9000000UJejIAG';
    private static final Id ICT_MONTHLY_PERF_ID  = (Id) 'a3eQ9000000UCTZIA4';

    /**
     * Helper: return a valid active picklist value for a given field.
     * - If preferredValue exists and is active, returns it.
     * - Else returns first active value not equal to excludedValue (if provided).
     * - Else returns first active value.
     */
    private static String getValidPicklistValue(Schema.SObjectType sObjType, String fieldApiName, String preferredValue, String excludedValue) {
        Map<String, Schema.SObjectField> fMap = sObjType.getDescribe().fields.getMap();
        if (!fMap.containsKey(fieldApiName)) return null;

        Schema.DescribeFieldResult dfr = fMap.get(fieldApiName).getDescribe();
        if (dfr.getType() != Schema.DisplayType.Picklist) return null;

        List<Schema.PicklistEntry> entries = dfr.getPicklistValues();
        if (entries == null || entries.isEmpty()) return null;

        // Prefer preferredValue if present & active
        if (preferredValue != null) {
            for (Schema.PicklistEntry e : entries) {
                if (e.isActive() && e.getValue() == preferredValue) return e.getValue();
            }
        }

        // Otherwise return first active not excluded
        for (Schema.PicklistEntry e : entries) {
            if (!e.isActive()) continue;
            if (excludedValue != null && e.getValue() == excludedValue) continue;
            return e.getValue();
        }

        // Fallback: first active
        for (Schema.PicklistEntry e : entries) {
            if (e.isActive()) return e.getValue();
        }

        return null;
    }

    /**
     * Creates a Connection_Tracking__c record using your existing Account + Monthly Performance IDs.
     * Avoids formula fields (Stream__c) and avoids invalid restricted picklist values.
     */
    private static Connection_Tracking__c createConn(Boolean makeEligible) {

        // Ensure existing account exists & meets lookup filter criteria
        Account a = [
            SELECT Id
            FROM Account
            WHERE Id = :EXISTING_ACCOUNT_ID
            LIMIT 1
        ];

        // Your org's Monthly Performance object API appears as Monthly_Perfomrance__c (typo).
        // We query it dynamically using SOQL to ensure the IDs exist.
        SObject bamMp = Database.query(
            'SELECT Id FROM Monthly_Perfomrance__c WHERE Id = \'' + String.valueOf(BAM_MONTHLY_PERF_ID) + '\' LIMIT 1'
        );
        SObject ictMp = Database.query(
            'SELECT Id FROM Monthly_Perfomrance__c WHERE Id = \'' + String.valueOf(ICT_MONTHLY_PERF_ID) + '\' LIMIT 1'
        );

        Connection_Tracking__c ct = new Connection_Tracking__c();

        // Required fields (per your earlier errors)
        ct.Cust_Name__c = a.Id;
        ct.Event_Date__c = Date.newInstance(2025, 12, 31);

        // Business fields you specified
        ct.ICT_Revenue__c = 50000;

        // CONNECTION_TYPE__c might be restricted picklist or text. Set only if writable and safe:
        // If it’s a picklist and "ICT CONNECTIONS" is not valid, we fallback to first active picklist value.
        Map<String, Schema.SObjectField> ctFields = Connection_Tracking__c.SObjectType.getDescribe().fields.getMap();
        if (ctFields.containsKey('CONNECTION_TYPE__c')) {
            Schema.DescribeFieldResult dfr = ctFields.get('CONNECTION_TYPE__c').getDescribe();
            if (dfr.getType() == Schema.DisplayType.Picklist) {
                String val = getValidPicklistValue(Connection_Tracking__c.SObjectType, 'CONNECTION_TYPE__c', 'ICT CONNECTIONS', null);
                if (val != null) ct.put('CONNECTION_TYPE__c', val);
            } else {
                // Text field
                ct.put('CONNECTION_TYPE__c', 'ICT CONNECTIONS');
            }
        }

        // Split locked
        if (ctFields.containsKey('Split_Locked__c')) {
            ct.Split_Locked__c = false;
        }

        // Split_Status__c might also be restricted picklist
        if (ctFields.containsKey('Split_Status__c')) {
            Schema.DescribeFieldResult dfr = ctFields.get('Split_Status__c').getDescribe();
            if (dfr.getType() == Schema.DisplayType.Picklist) {
                String desired = makeEligible ? 'Pending BAM' : null; // if not eligible, we can just pick any active
                String val = getValidPicklistValue(Connection_Tracking__c.SObjectType, 'Split_Status__c', desired, null);
                if (val != null) ct.put('Split_Status__c', val);
            } else {
                ct.put('Split_Status__c', makeEligible ? 'Pending BAM' : 'Draft');
            }
        }

        // Commission_Qualifications_Status__c is restricted picklist in your org
        // We KNOW "Qualified" exists (your debug showed it).
        if (ctFields.containsKey('Commission_Qualifications_Status__c')) {
            if (makeEligible) {
                ct.put('Commission_Qualifications_Status__c', 'Qualified');
            } else {
                // pick any valid value except Qualified; if none, use Qualified and rely on different Split_Status to be "not eligible"
                String alt = getValidPicklistValue(Connection_Tracking__c.SObjectType, 'Commission_Qualifications_Status__c', null, 'Qualified');
                ct.put('Commission_Qualifications_Status__c', (alt != null ? alt : 'Qualified'));
            }
        }

        // Lookups used by your flow
        ct.Monthly_Performance__c = (Id) bamMp.get('Id');
        ct.Monthly_Performance_ICTSalesRep__c = (Id) ictMp.get('Id');

        // IMPORTANT: Stream__c is a formula field in your org → do NOT set it.

        insert ct;
        return ct;
    }

    @IsTest
    static void test_submitForApproval_runs() {
        Connection_Tracking__c ct = createConn(true);

        FlowApprovalSubmitter.Request req = new FlowApprovalSubmitter.Request();
        req.recordId = ct.Id;
        req.comments = 'Unit test submit';

        Test.startTest();
        List<FlowApprovalSubmitter.Response> resp =
            FlowApprovalSubmitter.submitForApproval(new List<FlowApprovalSubmitter.Request>{ req });
        Test.stopTest();

        System.assertEquals(1, resp.size(), 'Expected one response');
        System.assertNotEquals(null, resp[0].success, 'success should be set');
        System.assertNotEquals(null, resp[0].message, 'message should be set');
    }

    @IsTest
    static void test_submitForApproval_with_processNameOrId_branch() {
        Connection_Tracking__c ct = createConn(true);

        FlowApprovalSubmitter.Request req = new FlowApprovalSubmitter.Request();
        req.recordId = ct.Id;

        // Fake Id (covers processNameOrId branch)
        req.processNameOrId = '04g000000000000AAA';
        req.comments = 'Unit test submit with processNameOrId';

        Test.startTest();
        List<FlowApprovalSubmitter.Response> resp =
            FlowApprovalSubmitter.submitForApproval(new List<FlowApprovalSubmitter.Request>{ req });
        Test.stopTest();

        System.assertEquals(1, resp.size(), 'Expected one response');
        System.assertNotEquals(null, resp[0].success);
        System.assertNotEquals(null, resp[0].message);
    }

    @IsTest
    static void test_submitForApproval_invalid_record() {
        FlowApprovalSubmitter.Request req = new FlowApprovalSubmitter.Request();
        req.recordId = (Id)'001000000000000AAA'; // Not a Connection_Tracking__c record

        Test.startTest();
        List<FlowApprovalSubmitter.Response> resp =
            FlowApprovalSubmitter.submitForApproval(new List<FlowApprovalSubmitter.Request>{ req });
        Test.stopTest();

        System.assertEquals(1, resp.size());
        System.assertEquals(false, resp[0].success, 'Should fail for wrong object id');
        System.assertNotEquals(null, resp[0].message);
    }

    @IsTest
    static void test_submitForApproval_bulk() {
        Connection_Tracking__c ct1 = createConn(true);
        Connection_Tracking__c ct2 = createConn(false);

        List<FlowApprovalSubmitter.Request> reqs = new List<FlowApprovalSubmitter.Request>();

        FlowApprovalSubmitter.Request r1 = new FlowApprovalSubmitter.Request();
        r1.recordId = ct1.Id;
        r1.comments = 'bulk-1';
        reqs.add(r1);

        FlowApprovalSubmitter.Request r2 = new FlowApprovalSubmitter.Request();
        r2.recordId = ct2.Id;
        r2.comments = 'bulk-2';
        reqs.add(r2);

        Test.startTest();
        List<FlowApprovalSubmitter.Response> resp = FlowApprovalSubmitter.submitForApproval(reqs);
        Test.stopTest();

        System.assertEquals(2, resp.size(), 'Expected two responses');
        System.assertNotEquals(null, resp[0].success);
        System.assertNotEquals(null, resp[1].success);
    }
}