trigger ComplaintTrigger on Complaint__c (after insert, after update, after delete, after undelete) {
    Set<Id> incidentIds = new Set<Id>();
    if (Trigger.new != null) {
        for (Complaint__c c : Trigger.new) {
            if (c.Outage_Incident__c != null) {
                incidentIds.add(c.Outage_Incident__c);
            }
        }
    }
    if (Trigger.old != null) {
        for (Complaint__c c : Trigger.old) {
            if (c.Outage_Incident__c != null) {
                incidentIds.add(c.Outage_Incident__c);
            }
        }
    }
    OutageIncidentService.recalculate(incidentIds);
}
