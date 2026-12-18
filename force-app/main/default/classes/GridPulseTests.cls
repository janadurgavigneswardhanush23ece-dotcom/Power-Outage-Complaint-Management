@isTest
private class GridPulseTests {

    @testSetup
    static void setup() {
        Feeder__c feeder = new Feeder__c(Name = 'MVP-11kV-03', Zone__c = 'East', Voltage_Level__c = '11 kV',
                                         Section_Officer__c = UserInfo.getUserId());
        insert feeder;

        Service_Connection__c sc = new Service_Connection__c(
            Name = '1121304567', Consumer_Name__c = 'Test Consumer', Category__c = 'Domestic',
            Phone__c = '9876543210', Feeder__c = feeder.Id);
        insert sc;

        Outage_Incident__c inc = new Outage_Incident__c(
            Feeder__c = feeder.Id, Status__c = 'Reported', Outage_Start__c = System.now().addHours(-2));
        insert inc;

        List<Complaint__c> complaints = new List<Complaint__c>();
        for (Integer i = 0; i < 30; i++) {
            complaints.add(new Complaint__c(
                Service_Connection__c = sc.Id, Outage_Incident__c = inc.Id,
                Complaint_Type__c = 'No Supply', Channel__c = 'Call Centre', Status__c = 'New'));
        }
        insert complaints;
    }

    @isTest
    static void countsComplaintsAndFlagsMajorOutage() {
        Outage_Incident__c inc = [SELECT Complaint_Count__c, Severity__c FROM Outage_Incident__c LIMIT 1];
        System.assertEquals(30, inc.Complaint_Count__c, 'All 30 complaints should be counted');
        System.assertEquals('Major', inc.Severity__c, '25+ complaints should flag a Major outage');
    }

    @isTest
    static void deletingComplaintsReducesCount() {
        Test.startTest();
        delete [SELECT Id FROM Complaint__c LIMIT 10];
        Test.stopTest();
        Outage_Incident__c inc = [SELECT Complaint_Count__c FROM Outage_Incident__c LIMIT 1];
        System.assertEquals(20, inc.Complaint_Count__c);
    }

    @isTest
    static void restoringIncidentResolvesComplaints() {
        Outage_Incident__c inc = [SELECT Id FROM Outage_Incident__c LIMIT 1];
        inc.Status__c = 'Restored';
        inc.Cause__c = 'Tree Fall';
        Test.startTest();
        update inc;
        Test.stopTest();

        inc = [SELECT Restored_Time__c FROM Outage_Incident__c WHERE Id = :inc.Id];
        System.assertNotEquals(null, inc.Restored_Time__c, 'Restoration time should be stamped');
        System.assertEquals(0, [SELECT COUNT() FROM Complaint__c WHERE Status__c != 'Resolved'],
            'Every linked complaint should be resolved');
    }

    @isTest
    static void boardReturnsOpenIncidents() {
        System.assertEquals(1, OutageBoardController.getOpenIncidents().size());
    }

    @isTest
    static void restApiCreatesComplaint() {
        setRequest('{"consumerNumber":"1121304567","complaintType":"No Supply","channel":"WhatsApp"}');
        Test.startTest();
        ComplaintRestService.logComplaint();
        Test.stopTest();
        System.assertEquals(201, RestContext.response.statusCode);
    }

    @isTest
    static void restApiRejectsUnknownConsumer() {
        setRequest('{"consumerNumber":"0000000000","complaintType":"No Supply"}');
        ComplaintRestService.logComplaint();
        System.assertEquals(404, RestContext.response.statusCode);
    }

    @isTest
    static void restApiRejectsMissingFields() {
        setRequest('{"channel":"WhatsApp"}');
        ComplaintRestService.logComplaint();
        System.assertEquals(400, RestContext.response.statusCode);
    }

    private static void setRequest(String json) {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/v1/complaints/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(json);
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }
}
