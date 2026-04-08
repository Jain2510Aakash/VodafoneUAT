public with sharing class FlowApprovalRecaller {

    public class Request {
        @InvocableVariable(required=true)
        public Id recordId;

        @InvocableVariable(required=false)
        public String comments;
    }

    public class Response {
        @InvocableVariable public Boolean success;
        @InvocableVariable public String message;
        @InvocableVariable public Integer removedCount;
    }

    @InvocableMethod(
        label='Recall Approval (Remove Work Items)'
        description='Recalls approval by removing any pending approval work items for the given record.'
    )
    public static List<Response> recall(List<Request> requests) {
        List<Response> out = new List<Response>();

        for (Request r : requests) {
            Response res = new Response();
            res.removedCount = 0;

            try {
                List<ProcessInstanceWorkitem> wis = [
                    SELECT Id
                    FROM ProcessInstanceWorkitem
                    WHERE ProcessInstance.TargetObjectId = :r.recordId
                ];

                if (wis.isEmpty()) {
                    res.success = true;
                    res.message = 'No pending approval work items found.';
                    out.add(res);
                    continue;
                }

                for (ProcessInstanceWorkitem wi : wis) {
                    Approval.ProcessWorkitemRequest wreq = new Approval.ProcessWorkitemRequest();
                    wreq.setWorkitemId(wi.Id);
                    wreq.setAction('Removed');
                    if (String.isNotBlank(r.comments)) wreq.setComments(r.comments);
                    Approval.process(wreq);
                    res.removedCount++;
                }

                res.success = true;
                res.message = 'Approval recalled successfully.';
            } catch (Exception e) {
                res.success = false;
                res.message = e.getMessage();
            }

            out.add(res);
        }

        return out;
    }
}