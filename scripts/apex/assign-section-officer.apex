// Makes Lakshmi AE the section officer of every feeder (run after create-demo-users.apex).
// New complaints then route escalations and compensation approvals to her.
Id lakshmi = [SELECT Id FROM User WHERE FirstName = 'Lakshmi' AND LastName = 'AE' LIMIT 1].Id;
List<Feeder__c> feeders = [SELECT Id FROM Feeder__c];
for (Feeder__c f : feeders) { f.Section_Officer__c = lakshmi; }
update feeders;
System.debug('Lakshmi AE now owns ' + feeders.size() + ' feeders.');
