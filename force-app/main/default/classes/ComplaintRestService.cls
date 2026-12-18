/**
 * POST /services/apexrest/v1/complaints
 * Body: {"consumerNumber":"1121304567","complaintType":"No Supply","channel":"WhatsApp","description":"..."}
 * Lets an IVR or WhatsApp chatbot log a complaint. The same flows run as for agent-created complaints.
 */
@RestResource(urlMapping='/v1/complaints/*')
global with sharing class ComplaintRestService {

    public class ComplaintRequest {
        public String consumerNumber;
        public String complaintType;
        public String channel;
        public String description;
    }

    @HttpPost
    global static void logComplaint() {
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        try {
            ComplaintRequest body = (ComplaintRequest) JSON.deserialize(
                RestContext.request.requestBody.toString(), ComplaintRequest.class);

            if (body == null || String.isBlank(body.consumerNumber) || String.isBlank(body.complaintType)) {
                respond(res, 400, new Map<String, Object>{ 'error' => 'consumerNumber and complaintType are required' });
                return;
            }

            List<Service_Connection__c> connections = [
                SELECT Id FROM Service_Connection__c WHERE Name = :body.consumerNumber LIMIT 1
            ];
            if (connections.isEmpty()) {
                respond(res, 404, new Map<String, Object>{ 'error' => 'Unknown consumer number' });
                return;
            }

            Complaint__c complaint = new Complaint__c(
                Service_Connection__c = connections[0].Id,
                Complaint_Type__c = body.complaintType,
                Channel__c = String.isBlank(body.channel) ? 'WhatsApp' : body.channel,
                Description__c = body.description,
                Status__c = 'New'
            );
            insert complaint;

            complaint = [
                SELECT Name, Priority__c, SLA_Due__c, Outage_Incident__r.Name, Outage_Incident__r.ETR__c
                FROM Complaint__c WHERE Id = :complaint.Id
            ];
            respond(res, 201, new Map<String, Object>{
                'complaintNumber' => complaint.Name,
                'priority' => complaint.Priority__c,
                'slaDue' => complaint.SLA_Due__c,
                'outageIncident' => complaint.Outage_Incident__r?.Name,
                'etr' => complaint.Outage_Incident__r?.ETR__c
            });
        } catch (Exception e) {
            respond(res, 400, new Map<String, Object>{ 'error' => e.getMessage() });
        }
    }

    private static void respond(RestResponse res, Integer status, Map<String, Object> payload) {
        res.statusCode = status;
        res.responseBody = Blob.valueOf(JSON.serialize(payload));
    }
}
