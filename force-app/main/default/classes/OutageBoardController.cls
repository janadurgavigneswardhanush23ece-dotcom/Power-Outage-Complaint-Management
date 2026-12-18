public with sharing class OutageBoardController {
    @AuraEnabled(cacheable=true)
    public static List<Outage_Incident__c> getOpenIncidents() {
        return [
            SELECT Id, Name, Feeder__r.Name, Feeder__r.Zone__c, Status__c, Severity__c, Cause__c,
                   Complaint_Count__c, Outage_Start__c, ETR__c, Duration_Hours__c
            FROM Outage_Incident__c
            WHERE Status__c NOT IN ('Restored', 'Closed')
            ORDER BY Complaint_Count__c DESC, Outage_Start__c ASC
            LIMIT 50
        ];
    }
}
