public with sharing class JobSheetAttachToNotesCtrl {

    public PageReference run() {
        Id rid = (Id)ApexPages.currentPage().getParameters().get('id');

        if (rid == null) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Missing record id.'));
            return null;
        }

        Corporate_Project__c cp = [
            SELECT Id,
                   Job_Code__c,
                   Customer_Name__r.Name,
                   Account_Manager__c,
                   ICT_Sales_Representative__c,
                   Project_Manager__c
            FROM Corporate_Project__c
            WHERE Id = :rid
            LIMIT 1
        ];

        String job = String.isBlank(cp.Job_Code__c) ? 'NOJOBCODE' : cp.Job_Code__c;
        String acc = (cp.Customer_Name__r == null || String.isBlank(cp.Customer_Name__r.Name))
            ? 'NOACCOUNT'
            : cp.Customer_Name__r.Name;

        String fileName = ('VodafonePNG_JobSheet_' + job + '_' + acc)
            .replaceAll('[\\\\/:*?"<>|#%&{}\\s]+', '_') + '.pdf';

        PageReference pdfPage = Page.VodafonePNG_JobSheetPDF;
        pdfPage.getParameters().put('id', String.valueOf(rid));

        Blob pdfBlob;
        if (Test.isRunningTest()) {
            pdfBlob = Blob.valueOf('UNIT_TEST_PDF');
        } else {
            pdfBlob = pdfPage.getContentAsPDF();
        }

        Attachment att = new Attachment(
            ParentId    = rid,
            Name        = fileName,
            Body        = pdfBlob,
            ContentType = 'application/pdf'
        );
        insert att;

        String recordUrl = URL.getOrgDomainUrl().toExternalForm()
            + '/lightning/r/Corporate_Project__c/' + cp.Id + '/view';

        try {
            sendJobSheetEmail(
                String.valueOf(cp.Account_Manager__c),
                String.valueOf(cp.ICT_Sales_Representative__c),
                String.valueOf(cp.Project_Manager__c),
                fileName,
                pdfBlob,
                recordUrl
            );
        } catch (Exception e) {
            ApexPages.addMessage(new ApexPages.Message(
                ApexPages.Severity.WARNING,
                'Job Sheet attached successfully, but email could not be sent: ' + e.getMessage()
            ));
        }

        PageReference back = new PageReference('/' + rid);
        back.setRedirect(true);
        return back;
    }

    private static void sendJobSheetEmail(
        String accountManagerVal,
        String liaisonVal,
        String projectManagerVal,
        String fileName,
        Blob pdfBlob,
        String recordUrl
    ) {
        Set<Id> userIds = new Set<Id>();
        Set<String> userNames = new Set<String>();

        addUserRef(accountManagerVal, userIds, userNames);
        addUserRef(liaisonVal, userIds, userNames);
        addUserRef(projectManagerVal, userIds, userNames);

        if (userIds.isEmpty() && userNames.isEmpty()) return;

        Map<Id, User> usersById = userIds.isEmpty()
            ? new Map<Id, User>()
            : new Map<Id, User>([
                SELECT Id, Email FROM User
                WHERE Id IN :userIds AND IsActive = true
            ]);

        Map<String, User> usersByName = new Map<String, User>();
        if (!userNames.isEmpty()) {
            for (User u : [
                SELECT Id, Name, Email
                FROM User
                WHERE Name IN :userNames AND IsActive = true
            ]) {
                if (!usersByName.containsKey(u.Name)) {
                    usersByName.put(u.Name, u);
                }
            }
        }

        Set<String> toEmails = new Set<String>();
        addResolvedEmail(accountManagerVal, usersById, usersByName, toEmails);
        addResolvedEmail(liaisonVal, usersById, usersByName, toEmails);
        addResolvedEmail(projectManagerVal, usersById, usersByName, toEmails);

        if (toEmails.isEmpty()) return;

        Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
        msg.setToAddresses(new List<String>(toEmails));

        // ✅ CC recipients
        msg.setCcAddresses(new List<String>{
            'mitesh.chandra@vodafone.com.pg',
            'gregory.mataenge@vodafone.com.pg'
        });

        msg.setSubject('Job Sheet Generated & Attached: ' + fileName);
        msg.setPlainTextBody(
            'Hi Team,' + '\n\n' +
            'The Job Sheet has been generated and attached to the Corporate Project record, and is included with this email.' + '\n\n' +
            'Record Link: ' + recordUrl + '\n' +
            'File Name: ' + fileName + '\n\n' +
            'Regards,' + '\n' +
            'Vodafone PNG'
        );

        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        efa.setFileName(fileName);
        efa.setBody(pdfBlob);
        efa.setContentType('application/pdf');
        msg.setFileAttachments(new Messaging.EmailFileAttachment[] { efa });

        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { msg });
    }

    private static void addUserRef(String val, Set<Id> userIds, Set<String> userNames) {
        if (String.isBlank(val)) return;
        val = val.trim();

        if (val.length() == 15 || val.length() == 18) {
            try {
                userIds.add((Id)val);
                return;
            } catch (Exception e) { }
        }
        userNames.add(val);
    }

    private static void addResolvedEmail(
        String val,
        Map<Id, User> usersById,
        Map<String, User> usersByName,
        Set<String> emails
    ) {
        if (String.isBlank(val)) return;
        val = val.trim();

        if (val.length() == 15 || val.length() == 18) {
            try {
                Id uid = (Id)val;
                if (usersById.containsKey(uid) && !String.isBlank(usersById.get(uid).Email)) {
                    emails.add(usersById.get(uid).Email);
                    return;
                }
            } catch (Exception e) { }
        }

        if (usersByName.containsKey(val) && !String.isBlank(usersByName.get(val).Email)) {
            emails.add(usersByName.get(val).Email);
        }
    }
}