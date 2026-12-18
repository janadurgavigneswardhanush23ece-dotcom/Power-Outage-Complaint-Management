// Creates the three demo users, puts them in their roles, assigns permission sets,
// Then run assign-section-officer.apex to make Lakshmi AE the section officer of every feeder.
// Run AFTER deploy and load-demo-data:
//   sf apex run --file scripts/apex/create-demo-users.apex --target-org gridpulse
// Uses Salesforce Platform licences (Developer Edition includes a few).

String demoEmail = 'janadurgavigneswardhanush.23.ece@anits.edu.in';   // all three users' emails go here

String suffix = '.' + UserInfo.getOrganizationId().substring(10, 15).toLowerCase() + '@gridpulse.demo';
Id platformProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard Platform User' LIMIT 1].Id;

Map<String, Id> roleIds = new Map<String, Id>();
for (UserRole r : [SELECT Id, DeveloperName FROM UserRole
                   WHERE DeveloperName IN ('Assistant_Engineer', 'Crew_Supervisor', 'Call_Centre_Agent')]) {
    roleIds.put(r.DeveloperName, r.Id);
}
Map<String, Id> permSetIds = new Map<String, Id>();
for (PermissionSet ps : [SELECT Id, Name FROM PermissionSet
                         WHERE Name IN ('GridPulse_Call_Centre_Agent', 'GridPulse_Section_Officer')]) {
    permSetIds.put(ps.Name, ps.Id);
}

List<List<String>> specs = new List<List<String>>{
    // first, last, alias, role, permission set
    new List<String>{ 'Ravi', 'Agent', 'ragent', 'Call_Centre_Agent', 'GridPulse_Call_Centre_Agent' },
    new List<String>{ 'Lakshmi', 'AE', 'lae', 'Assistant_Engineer', 'GridPulse_Section_Officer' },
    new List<String>{ 'Kiran', 'Supervisor', 'ksuper', 'Crew_Supervisor', 'GridPulse_Section_Officer' }
};

List<User> users = new List<User>();
for (List<String> s : specs) {
    users.add(new User(
        FirstName = s[0], LastName = s[1], Alias = s[2],
        Username = s[0].toLowerCase() + '.' + s[1].toLowerCase() + suffix,
        CommunityNickname = s[2] + suffix.substring(1, 6),
        Email = demoEmail, ProfileId = platformProfileId, UserRoleId = roleIds.get(s[3]),
        TimeZoneSidKey = 'Asia/Kolkata', LocaleSidKey = 'en_IN',
        EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US', UserPermissionsSFContentUser = false, UserPermissionsMarketingUser = false));
}
insert users;

List<PermissionSetAssignment> psas = new List<PermissionSetAssignment>();
for (Integer i = 0; i < users.size(); i++) {
    psas.add(new PermissionSetAssignment(AssigneeId = users[i].Id, PermissionSetId = permSetIds.get(specs[i][4])));
}
insert psas;

for (User u : users) {
    System.debug('Created ' + u.FirstName + ' ' + u.LastName + ' -> ' + u.Username);
}
