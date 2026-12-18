trigger OutageIncidentTrigger on Outage_Incident__c (before update, after update) {
    if (Trigger.isBefore) {
        OutageIncidentService.stampRestoration(Trigger.new, Trigger.oldMap);
    } else {
        OutageIncidentService.resolveLinkedComplaints(Trigger.new, Trigger.oldMap);
    }
}
