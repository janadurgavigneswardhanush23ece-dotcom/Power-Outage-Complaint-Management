/**
 * End-to-end tests for the GridPulse 360 flows.
 * Flows deploy as Draft, so each test first checks the flow is active and skips its
 * assertions otherwise. After you activate the flows, run this class to prove they work.
 */
@isTest
private class GridPulseFlowTests {

    private static Boolean isActive(String flowApiName) {
        List<FlowDefinitionView> defs = [
            SELECT IsActive FROM FlowDefinitionView WHERE ApiName = :flowApiName LIMIT 1
        ];
        return !defs.isEmpty() && defs[0].IsActive;
    }

    @testSetup
    static void setup() {
        Feeder__c feeder = new Feeder__c(Name = 'TST-11kV-01', Zone__c = 'East', Voltage_Level__c = '11 kV',
                                         Section_Officer__c = UserInfo.getUserId());
        insert feeder;
        insert new List<Service_Connection__c>{
            new Service_Connection__c(Name = '9000000001', Consumer_Name__c = 'Home Consumer', Category__c = 'Domestic',
                                      Phone__c = '9876500001', Feeder__c = feeder.Id),
            new Service_Connection__c(Name = '9000000002', Consumer_Name__c = 'City Hospital', Category__c = 'Critical Care',
                                      Phone__c = '9876500002', Feeder__c = feeder.Id)
        };
        insert new Field_Crew__c(Name = 'Test Crew', Zone__c = 'East', Availability__c = 'Available');
    }

    private static Complaint__c newComplaint(String consumerNo, String type) {
        Service_Connection__c sc = [SELECT Id FROM Service_Connection__c WHERE Name = :consumerNo];
        Complaint__c c = new Complaint__c(Service_Connection__c = sc.Id, Complaint_Type__c = type, Channel__c = 'Call Centre');
        insert c;
        return [SELECT Priority__c, SLA_Due__c, Feeder__c, Section_Officer__c, Outage_Incident__c, Status__c
                FROM Complaint__c WHERE Id = :c.Id];
    }

    @isTest
    static void setsPriorityAndSla() {
        if (!isActive('Complaint_Set_Priority_and_SLA')) return;
        Test.startTest();
        Complaint__c general = newComplaint('9000000001', 'Low Voltage');
        Complaint__c hospital = newComplaint('9000000002', 'Low Voltage');
        Complaint__c hazard = newComplaint('9000000001', 'Line Snapped / Sparking');
        Complaint__c minor = newComplaint('9000000001', 'Voltage Fluctuation');
        Test.stopTest();

        System.assertEquals('Medium', general.Priority__c);
        System.assertEquals('High', hospital.Priority__c, 'Critical-care consumers get High priority');
        System.assertEquals('Critical', hazard.Priority__c, 'Safety hazards get Critical priority');
        System.assertEquals('Low', minor.Priority__c);
        System.assertNotEquals(null, general.SLA_Due__c, 'SLA due time comes from SLA Policy metadata');
        System.assertNotEquals(null, general.Feeder__c, 'Feeder copied from the service connection');
        System.assertEquals(UserInfo.getUserId(), general.Section_Officer__c, 'Section officer copied from the feeder');
    }

    @isTest
    static void groupsComplaintsIntoOneOutage() {
        if (!isActive('Complaint_Link_Outage_and_Escalate')) return;
        Test.startTest();
        Complaint__c first = newComplaint('9000000001', 'No Supply');
        Complaint__c second = newComplaint('9000000002', 'No Supply');
        Test.stopTest();

        System.assertNotEquals(null, first.Outage_Incident__c, 'First no-supply complaint opens an outage');
        System.assertEquals(first.Outage_Incident__c, second.Outage_Incident__c, 'Same feeder, same outage');
        System.assertEquals('Linked to Outage', second.Status__c);
        System.assertEquals(1, [SELECT COUNT() FROM Outage_Incident__c]);
        System.assertEquals(2, [SELECT Complaint_Count__c FROM Outage_Incident__c].Complaint_Count__c);
    }

    @isTest
    static void crewAvailabilityFollowsIncident() {
        if (!isActive('Incident_Crew_Availability_Sync')) return;
        Feeder__c feeder = [SELECT Id FROM Feeder__c LIMIT 1];
        Field_Crew__c crew = [SELECT Id FROM Field_Crew__c LIMIT 1];
        Outage_Incident__c inc = new Outage_Incident__c(Feeder__c = feeder.Id, Status__c = 'Reported', Outage_Start__c = System.now().addHours(-1));
        insert inc;

        Test.startTest();
        inc.Assigned_Crew__c = crew.Id;
        update inc;
        System.assertEquals('On Job', [SELECT Availability__c FROM Field_Crew__c WHERE Id = :crew.Id].Availability__c);
        System.assertEquals('Crew Assigned', [SELECT Status__c FROM Outage_Incident__c WHERE Id = :inc.Id].Status__c);

        inc.Status__c = 'Restored';
        inc.Cause__c = 'Tree Fall';
        update inc;
        Test.stopTest();
        System.assertEquals('Available', [SELECT Availability__c FROM Field_Crew__c WHERE Id = :crew.Id].Availability__c);
    }

    @isTest
    static void blocksOffDutyCrew() {
        Feeder__c feeder = [SELECT Id FROM Feeder__c LIMIT 1];
        Field_Crew__c crew = new Field_Crew__c(Name = 'Night Crew', Zone__c = 'East', Availability__c = 'Off Duty');
        insert crew;
        Outage_Incident__c inc = new Outage_Incident__c(Feeder__c = feeder.Id, Status__c = 'Reported', Outage_Start__c = System.now(),
                                                        Assigned_Crew__c = crew.Id);
        try {
            insert inc;
            System.assert(false, 'Off-duty crew should be rejected');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('off duty'), e.getMessage());
        }
    }

    @isTest
    static void requiresCauseToRestore() {
        Feeder__c feeder = [SELECT Id FROM Feeder__c LIMIT 1];
        Outage_Incident__c inc = new Outage_Incident__c(Feeder__c = feeder.Id, Status__c = 'Reported', Outage_Start__c = System.now());
        insert inc;
        inc.Status__c = 'Restored';
        try {
            update inc;
            System.assert(false, 'Restoring without a cause should be rejected');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('cause'), e.getMessage());
        }
    }
}
