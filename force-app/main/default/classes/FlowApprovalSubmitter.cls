public with sharing class FlowApprovalSubmitter {

    public class Request {
        @InvocableVariable(required=true)
        public Id recordId;

        // Optional: pass ProcessDefinition Id (04g...) or developer name
        @InvocableVariable(required=false)
        public String processNameOrId;

        @InvocableVariable(required=false)
        public String comments;
    }

    public class Response {
        @InvocableVariable
        public Boolean success;

        @InvocableVariable
        public String message;

        @InvocableVariable
        public Id instanceId;
    }

    @InvocableMethod(
        label='Submit Record for Approval (Flow)'
        description='Submits a record into an approval process from Flow (Screen Flow compatible).'
    )
    public static List<Response> submitForApproval(List<Request> requests) {
        List<Response> results = new List<Response>();

        for (Request r : requests) {
            Response res = new Response();
            try {
                Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
                req.setObjectId(r.recordId);

                if (String.isNotBlank(r.processNameOrId)) {
                    req.setProcessDefinitionNameOrId(r.processNameOrId);
                }
                if (String.isNotBlank(r.comments)) {
                    req.setComments(r.comments);
                }

                Approval.ProcessResult pr = Approval.process(req);

                res.success = pr.isSuccess();
                res.instanceId = pr.getInstanceId();
                res.message = pr.isSuccess()
                    ? 'Submitted for approval successfully.'
                    : 'Approval submission returned not-successful.';
            } catch (Exception e) {
                res.success = false;
                res.instanceId = null;
                res.message = e.getMessage();
            }
            results.add(res);
        }

        return results;
    }
}