delete [SELECT Id FROM Case];
delete [SELECT Id FROM Account];

List<Account> buf = new List<Account>();
for (Integer i = 1; i <= 400; i++) {
    buf.add(new Account(Name = 'Standard Co ' + i, Industry = 'Retail'));
    if (buf.size() == 100) { insert buf; buf.clear(); }
}
if (!buf.isEmpty()) insert buf;
buf.clear();

List<String> rootNames = new List<String>{ 'BDIAIT', 'Meridian Freight', 'Halcyon Health' };
List<Account> roots = new List<Account>();
for (String n : rootNames) roots.add(new Account(Name = n, Industry = 'Finance', Breakdown__c = (n == 'BDIAIT')));
insert roots;

List<Account> kids = new List<Account>();
for (Account r : roots) {
    for (Integer k = 1; k <= 3; k++) kids.add(new Account(Name = r.Name + ' Div ' + k, ParentId = r.Id));
}
insert kids;

List<Account> grandkids = new List<Account>();
for (Account k : kids) {
    for (Integer g = 1; g <= 3; g++) grandkids.add(new Account(Name = k.Name + ' Site ' + g, ParentId = k.Id));
}
insert grandkids;

for (Account r : roots) r.VIP__c = true;
update roots;

Account stdBreak = [SELECT Id FROM Account WHERE Name = 'Standard Co 1' LIMIT 1];
stdBreak.Breakdown__c = true;
update stdBreak;

List<Case> cb = new List<Case>();
for (Account r : roots) {
    cb.add(new Case(AccountId = r.Id, Subject = 'Outage - ' + r.Name, Priority = 'High', Status = 'New'));
}
for (Integer i = 0; i < 9; i++) {
    cb.add(new Case(AccountId = kids[i].Id, Subject = 'Escalation - ' + kids[i].Name, Priority = 'High', Status = 'New'));
    cb.add(new Case(AccountId = grandkids[i].Id, Subject = 'Enquiry - ' + grandkids[i].Name, Priority = 'Medium', Status = 'New'));
}
insert cb;
cb.clear();

List<Account> stds = [SELECT Id, Name FROM Account WHERE Name LIKE 'Standard Co %' ORDER BY Name LIMIT 60];
for (Account a : stds) {
    cb.add(new Case(AccountId = a.Id, Subject = 'Request - ' + a.Name, Priority = 'Medium', Status = 'New'));
    if (cb.size() == 50) { insert cb; cb.clear(); }
}
if (!cb.isEmpty()) insert cb;

List<Case> stdCases = [SELECT Id FROM Case WHERE Account.Name LIKE 'Standard Co %' ORDER BY CreatedDate LIMIT 12];
List<String> bands = new List<String>{ 'B1', 'B2', 'B3', 'B4', 'B5', 'B6' };
for (Integer i = 0; i < stdCases.size(); i++) {
    stdCases[i].Priority_Tier__c = bands[Math.mod(i, 6)];
}
update stdCases;

System.debug('accounts=' + [SELECT COUNT() FROM Account] + ' cases=' + [SELECT COUNT() FROM Case]);
System.debug('rank0=' + [SELECT COUNT() FROM Case WHERE Priority_Rank__c = 0]);
System.debug('vipcases=' + [SELECT COUNT() FROM Case WHERE Priority_Tier__c = 'A1']);

