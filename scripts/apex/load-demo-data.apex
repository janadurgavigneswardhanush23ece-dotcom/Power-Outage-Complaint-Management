// GridPulse 360 demo data loader
// Run: sf apex run --file scripts/apex/load-demo-data.apex --target-org gridpulse
// 1) Put your own email below so you receive the consumer notifications in the demo.
String demoEmail = 'janadurgavigneswardhanush.23.ece@anits.edu.in';
// 2) Section officer for every feeder. Defaults to you. To use Lakshmi AE instead, replace the line below with:
//    Id sectionOfficerId = [SELECT Id FROM User WHERE Name = 'Lakshmi AE' LIMIT 1].Id;
Id sectionOfficerId = UserInfo.getUserId();

List<Feeder__c> feeders = new List<Feeder__c>{
    new Feeder__c(Name = 'MVP-11kV-01', Substation__c = 'Madhurawada 33/11 kV SS', Zone__c = 'East', Voltage_Level__c = '11 kV', Section_Officer__c = sectionOfficerId),
    new Feeder__c(Name = 'MVP-11kV-02', Substation__c = 'Madhurawada 33/11 kV SS', Zone__c = 'East', Voltage_Level__c = '11 kV', Section_Officer__c = sectionOfficerId),
    new Feeder__c(Name = 'GJW-11kV-01', Substation__c = 'Gajuwaka 33/11 kV SS', Zone__c = 'South', Voltage_Level__c = '11 kV', Section_Officer__c = sectionOfficerId),
    new Feeder__c(Name = 'GJW-11kV-02', Substation__c = 'Gajuwaka 33/11 kV SS', Zone__c = 'South', Voltage_Level__c = '11 kV', Section_Officer__c = sectionOfficerId),
    new Feeder__c(Name = 'SMN-11kV-01', Substation__c = 'Simhachalam 33/11 kV SS', Zone__c = 'North', Voltage_Level__c = '11 kV', Section_Officer__c = sectionOfficerId),
    new Feeder__c(Name = 'PDR-11kV-01', Substation__c = 'Pendurthi 33/11 kV SS', Zone__c = 'West', Voltage_Level__c = '11 kV', Section_Officer__c = sectionOfficerId),
    new Feeder__c(Name = 'DBG-11kV-01', Substation__c = 'Dabagardens 33/11 kV SS', Zone__c = 'East', Voltage_Level__c = '11 kV', Section_Officer__c = sectionOfficerId),
    new Feeder__c(Name = 'KRM-33kV-01', Substation__c = 'Kurmannapalem 132/33 kV SS', Zone__c = 'South', Voltage_Level__c = '33 kV', Section_Officer__c = sectionOfficerId)
};
insert feeders;
Map<String, Id> feederIds = new Map<String, Id>();
for (Feeder__c f : feeders) { feederIds.put(f.Name, f.Id); }

insert new List<Field_Crew__c>{
    new Field_Crew__c(Name = 'Crew Alpha - East', Zone__c = 'East', Lead_Lineman_Phone__c = '9848012345', Availability__c = 'Available'),
    new Field_Crew__c(Name = 'Crew Bravo - South', Zone__c = 'South', Lead_Lineman_Phone__c = '9848023456', Availability__c = 'Available'),
    new Field_Crew__c(Name = 'Crew Charlie - North', Zone__c = 'North', Lead_Lineman_Phone__c = '9848034567', Availability__c = 'Available'),
    new Field_Crew__c(Name = 'Crew Delta - West', Zone__c = 'West', Lead_Lineman_Phone__c = '9848045678', Availability__c = 'Off Duty')
};

List<Service_Connection__c> connections = new List<Service_Connection__c>();
connections.add(new Service_Connection__c(Name = '1121300000', Consumer_Name__c = 'Ravi Rao', Phone__c = '9447712782', Category__c = 'Commercial', Life_Support__c = false, Feeder__c = feederIds.get('MVP-11kV-01'), Address__c = 'Door 10-51, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300001', Consumer_Name__c = 'Lakshmi Varma', Phone__c = '9798935572', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('MVP-11kV-02'), Address__c = 'Door 4-10, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300002', Consumer_Name__c = 'Suresh Prasad', Phone__c = '9981836553', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('GJW-11kV-01'), Address__c = 'Door 35-13, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300003', Consumer_Name__c = 'Sri Sai Multispeciality Hospital', Phone__c = '9492655486', Category__c = 'Critical Care', Life_Support__c = false, Feeder__c = feederIds.get('GJW-11kV-02'), Address__c = 'Door 38-8, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300004', Consumer_Name__c = 'Venkat Reddy', Phone__c = '9644854973', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('SMN-11kV-01'), Address__c = 'Door 14-5, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300005', Consumer_Name__c = 'Anitha Devi', Phone__c = '9192285142', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('PDR-11kV-01'), Address__c = 'Door 28-54, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300006', Consumer_Name__c = 'Kiran Raju', Phone__c = '9175006691', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('DBG-11kV-01'), Address__c = 'Door 16-12, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300007', Consumer_Name__c = 'Sravani Naidu', Phone__c = '9691682483', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('KRM-33kV-01'), Address__c = 'Door 28-8, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300008', Consumer_Name__c = 'Ramesh Kumar', Phone__c = '9987825707', Category__c = 'Domestic', Life_Support__c = true, Feeder__c = feederIds.get('MVP-11kV-01'), Address__c = 'Door 37-16, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300009', Consumer_Name__c = 'Bhavani Murthy', Phone__c = '9339701014', Category__c = 'Commercial', Life_Support__c = false, Feeder__c = feederIds.get('MVP-11kV-02'), Address__c = 'Door 41-81, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300010', Consumer_Name__c = 'Prasad Rao', Phone__c = '9725988156', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('GJW-11kV-01'), Address__c = 'Door 4-74, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300011', Consumer_Name__c = 'Divya Varma', Phone__c = '9728720317', Category__c = 'Agricultural', Life_Support__c = false, Feeder__c = feederIds.get('GJW-11kV-02'), Address__c = 'Door 26-7, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300012', Consumer_Name__c = 'Srinivas Prasad', Phone__c = '9337384804', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('SMN-11kV-01'), Address__c = 'Door 3-72, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300013', Consumer_Name__c = 'Swathi Sastry', Phone__c = '9242995371', Category__c = 'Industrial', Life_Support__c = false, Feeder__c = feederIds.get('PDR-11kV-01'), Address__c = 'Door 19-54, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300014', Consumer_Name__c = 'Naresh Reddy', Phone__c = '9254892713', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('DBG-11kV-01'), Address__c = 'Door 35-16, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300015', Consumer_Name__c = 'Keerthi Devi', Phone__c = '9713013910', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('KRM-33kV-01'), Address__c = 'Door 20-72, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300016', Consumer_Name__c = 'Mohan Raju', Phone__c = '9976309003', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('MVP-11kV-01'), Address__c = 'Door 44-24, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300017', Consumer_Name__c = 'Arogya Dialysis Centre', Phone__c = '9210655224', Category__c = 'Critical Care', Life_Support__c = false, Feeder__c = feederIds.get('MVP-11kV-02'), Address__c = 'Door 38-74, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300018', Consumer_Name__c = 'Satish Kumar', Phone__c = '9786028113', Category__c = 'Commercial', Life_Support__c = false, Feeder__c = feederIds.get('GJW-11kV-01'), Address__c = 'Door 13-48, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300019', Consumer_Name__c = 'Harika Murthy', Phone__c = '9204615284', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('GJW-11kV-02'), Address__c = 'Door 36-92, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300020', Consumer_Name__c = 'Ravi Rao', Phone__c = '9167419149', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('SMN-11kV-01'), Address__c = 'Door 37-8, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300021', Consumer_Name__c = 'Lakshmi Varma', Phone__c = '9764656492', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('PDR-11kV-01'), Address__c = 'Door 14-64, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300022', Consumer_Name__c = 'Suresh Prasad', Phone__c = '9830573909', Category__c = 'Agricultural', Life_Support__c = false, Feeder__c = feederIds.get('DBG-11kV-01'), Address__c = 'Door 35-55, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300023', Consumer_Name__c = 'Padma Sastry', Phone__c = '9934543046', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('KRM-33kV-01'), Address__c = 'Door 21-60, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300024', Consumer_Name__c = 'Venkat Reddy', Phone__c = '9728742260', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('MVP-11kV-01'), Address__c = 'Door 60-59, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300025', Consumer_Name__c = 'Anitha Devi', Phone__c = '9488246102', Category__c = 'Domestic', Life_Support__c = true, Feeder__c = feederIds.get('MVP-11kV-02'), Address__c = 'Door 20-32, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300026', Consumer_Name__c = 'Kiran Raju', Phone__c = '9952958473', Category__c = 'Industrial', Life_Support__c = false, Feeder__c = feederIds.get('GJW-11kV-01'), Address__c = 'Door 12-90, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300027', Consumer_Name__c = 'Sravani Naidu', Phone__c = '9937335688', Category__c = 'Commercial', Life_Support__c = false, Feeder__c = feederIds.get('GJW-11kV-02'), Address__c = 'Door 16-11, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300028', Consumer_Name__c = 'Ramesh Kumar', Phone__c = '9716782763', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('SMN-11kV-01'), Address__c = 'Door 20-68, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300029', Consumer_Name__c = 'Bhavani Murthy', Phone__c = '9631627137', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('PDR-11kV-01'), Address__c = 'Door 57-44, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300030', Consumer_Name__c = 'Prasad Rao', Phone__c = '9883235912', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('DBG-11kV-01'), Address__c = 'Door 29-37, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300031', Consumer_Name__c = 'Divya Varma', Phone__c = '9753864767', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('KRM-33kV-01'), Address__c = 'Door 5-16, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300032', Consumer_Name__c = 'Srinivas Prasad', Phone__c = '9649683695', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('MVP-11kV-01'), Address__c = 'Door 27-22, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300033', Consumer_Name__c = 'Swathi Sastry', Phone__c = '9912973887', Category__c = 'Agricultural', Life_Support__c = false, Feeder__c = feederIds.get('MVP-11kV-02'), Address__c = 'Door 22-20, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300034', Consumer_Name__c = 'Naresh Reddy', Phone__c = '9625020128', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('GJW-11kV-01'), Address__c = 'Door 27-6, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300035', Consumer_Name__c = 'Keerthi Devi', Phone__c = '9817491316', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('GJW-11kV-02'), Address__c = 'Door 5-98, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300036', Consumer_Name__c = 'Mohan Raju', Phone__c = '9699229278', Category__c = 'Commercial', Life_Support__c = false, Feeder__c = feederIds.get('SMN-11kV-01'), Address__c = 'Door 37-41, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300037', Consumer_Name__c = 'Jyothi Naidu', Phone__c = '9465203600', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('PDR-11kV-01'), Address__c = 'Door 45-45, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300038', Consumer_Name__c = 'Satish Kumar', Phone__c = '9738199795', Category__c = 'Domestic', Life_Support__c = false, Feeder__c = feederIds.get('DBG-11kV-01'), Address__c = 'Door 32-75, Visakhapatnam'));
connections.add(new Service_Connection__c(Name = '1121300039', Consumer_Name__c = 'Harika Murthy', Phone__c = '9955656247', Category__c = 'Industrial', Life_Support__c = false, Feeder__c = feederIds.get('KRM-33kV-01'), Address__c = 'Door 30-9, Visakhapatnam'));
// Give the first five consumers (incl. the hospital, 1121300003) your email for the demo
for (Integer i = 0; i < 5; i++) { connections[i].Email__c = demoEmail; }
insert connections;
System.debug('Loaded ' + feeders.size() + ' feeders, 4 crews and ' + connections.size() + ' service connections.');
