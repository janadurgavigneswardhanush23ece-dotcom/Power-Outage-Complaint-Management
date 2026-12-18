// Deletes all GridPulse 360 transactional and demo data so you can reload it.
delete [SELECT Id FROM Complaint__c];
delete [SELECT Id FROM Outage_Incident__c];
delete [SELECT Id FROM Service_Connection__c];
delete [SELECT Id FROM Field_Crew__c];
delete [SELECT Id FROM Feeder__c];
