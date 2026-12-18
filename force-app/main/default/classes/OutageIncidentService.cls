/**
 * GridPulse 360 - business logic for outage incidents.
 * - recalculate(): keeps Complaint_Count__c in sync and flags Major outages.
 * - stampRestoration(): sets Restored_Time__c when an incident is restored.
 * - resolveLinkedComplaints(): bulk-resolves every open complaint on a restored incident.
 * Runs without sharing on purpose: it is system automation, and the crew supervisor who restores
 * an incident must be able to resolve complaints owned by call-centre agents.
 */
public without sharing class OutageIncidentService {

    public static final Integer MAJOR_OUTAGE_THRESHOLD = 25;

    public static void recalculate(Set<Id> incidentIds) {
        if (incidentIds == null || incidentIds.isEmpty()) {
            return;
        }
        Map<Id, Integer> counts = new Map<Id, Integer>();
        for (Id incidentId : incidentIds) {
            counts.put(incidentId, 0);
        }
        for (AggregateResult ar : [
            SELECT Outage_Incident__c inc, COUNT(Id) total
            FROM Complaint__c
            WHERE Outage_Incident__c IN :incidentIds
            GROUP BY Outage_Incident__c
        ]) {
            counts.put((Id) ar.get('inc'), (Integer) ar.get('total'));
        }

        List<Outage_Incident__c> updates = new List<Outage_Incident__c>();
        for (Outage_Incident__c inc : [
            SELECT Id, Complaint_Count__c, Severity__c
            FROM Outage_Incident__c
            WHERE Id IN :counts.keySet()
        ]) {
            Integer total = counts.get(inc.Id);
            Boolean changed = inc.Complaint_Count__c != total;
            inc.Complaint_Count__c = total;
            if (total >= MAJOR_OUTAGE_THRESHOLD && inc.Severity__c != 'Major') {
                inc.Severity__c = 'Major';
                changed = true;
            }
            if (changed) {
                updates.add(inc);
            }
        }
        if (!updates.isEmpty()) {
            update updates;
        }
    }

    public static void stampRestoration(List<Outage_Incident__c> incidents, Map<Id, Outage_Incident__c> oldMap) {
        for (Outage_Incident__c inc : incidents) {
            if (justRestored(inc, oldMap) && inc.Restored_Time__c == null) {
                inc.Restored_Time__c = System.now();
            }
        }
    }

    public static void resolveLinkedComplaints(List<Outage_Incident__c> incidents, Map<Id, Outage_Incident__c> oldMap) {
        Set<Id> restoredIds = new Set<Id>();
        for (Outage_Incident__c inc : incidents) {
            if (justRestored(inc, oldMap)) {
                restoredIds.add(inc.Id);
            }
        }
        if (restoredIds.isEmpty()) {
            return;
        }
        List<Complaint__c> toResolve = [
            SELECT Id
            FROM Complaint__c
            WHERE Outage_Incident__c IN :restoredIds
              AND Status__c NOT IN ('Resolved', 'Closed')
        ];
        Datetime now = System.now();
        for (Complaint__c c : toResolve) {
            c.Status__c = 'Resolved';
            c.Resolved_On__c = now;
        }
        if (!toResolve.isEmpty()) {
            update toResolve;
        }
    }

    private static Boolean justRestored(Outage_Incident__c inc, Map<Id, Outage_Incident__c> oldMap) {
        return inc.Status__c == 'Restored'
            && oldMap != null
            && oldMap.get(inc.Id).Status__c != 'Restored';
    }
}
