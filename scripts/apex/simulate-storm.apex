// Simulates a storm tripping feeder PDR-11kV-01: 26 consumer complaints arrive.
// The first complaint opens the outage incident; the next 25 join it, so the incident turns Major.
// Run AFTER the flows are active: sf apex run --file scripts/apex/simulate-storm.apex --target-org gridpulse
List<Service_Connection__c> consumers = [
    SELECT Id FROM Service_Connection__c WHERE Feeder__r.Name = 'PDR-11kV-01' ORDER BY Name
];
List<String> channels = new List<String>{ 'Call Centre', 'WhatsApp', 'Web Portal', 'Mobile App', 'Call Centre' };

// First report opens the incident
insert new Complaint__c(Service_Connection__c = consumers[0].Id, Complaint_Type__c = 'No Supply',
    Channel__c = 'Call Centre', Description__c = 'Heavy wind, power off in the whole colony');

// 25 more reports on the same feeder
List<Complaint__c> more = new List<Complaint__c>();
for (Integer i = 0; i < 25; i++) {
    more.add(new Complaint__c(
        Service_Connection__c = consumers[Math.mod(i, consumers.size())].Id,
        Complaint_Type__c = (i == 7) ? 'Line Snapped / Sparking' : 'No Supply',
        Channel__c = channels[Math.mod(i, channels.size())],
        Description__c = (i == 7) ? 'Wire fallen on road near bus stop, sparking' : 'No power since the storm'));
}
insert more;

Outage_Incident__c inc = [SELECT Name, Complaint_Count__c, Severity__c FROM Outage_Incident__c
                          WHERE Feeder__r.Name = 'PDR-11kV-01' ORDER BY CreatedDate DESC LIMIT 1];
System.debug(inc.Name + ': ' + inc.Complaint_Count__c + ' complaints, severity ' + inc.Severity__c);
