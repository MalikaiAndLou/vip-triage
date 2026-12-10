delete [SELECT Id FROM Case];
delete [SELECT Id FROM Account];

List<Id> stdIds = new List<Id>();
List<String> stdNames = new List<String>();
List<Account> buf = new List<Account>();

Account contoso = new Account(Name = 'Contoso Retail', Industry = 'Retail');
insert contoso;
stdIds.add(contoso.Id);
stdNames.add(contoso.Name);

List<String> n1 = new List<String>{ 'Harbor', 'Cedar', 'Summit', 'Ironwood', 'Blue Ridge', 'Lakeside', 'Granite', 'Willow', 'Copper', 'Northgate', 'Pinehurst', 'Redstone', 'Silverline', 'Brookside', 'Fairview', 'Stonebridge', 'Marlin', 'Alder', 'Kestrel', 'Highpoint' };
List<String> n2 = new List<String>{ 'Logistics', 'Dental', 'Roofing', 'Medical', 'Supply', 'Freight', 'Foods', 'Electric', 'Plumbing', 'Interiors', 'Print', 'Pharmacy', 'Landscaping', 'Machine', 'Staffing', 'Textiles', 'Optics', 'Wellness', 'Auto', 'Marine' };

for (String x : n1) {
    for (String y : n2) {
        buf.add(new Account(Name = x + ' ' + y));
        if (buf.size() == 100) {
            insert buf;
            for (Account a : buf) { stdIds.add(a.Id); stdNames.add(a.Name); }
            buf.clear();
        }
    }
}
if (!buf.isEmpty()) {
    insert buf;
    for (Account a : buf) { stdIds.add(a.Id); stdNames.add(a.Name); }
    buf.clear();
}

List<String> rootNames = new List<String>{ 'BDIAIT', 'Meridian Freight', 'Halcyon Health' };
List<Account> roots = new List<Account>();
for (String n : rootNames) roots.add(new Account(Name = n, Industry = 'Finance'));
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

Account divOne = [SELECT Id FROM Account WHERE Name = 'BDIAIT Div 1' LIMIT 1];
divOne.Breakdown__c = true;
update divOne;

for (Account r : roots) r.VIP__c = true;
update roots;

Account stdBreak = [SELECT Id FROM Account WHERE Name = 'Contoso Retail' LIMIT 1];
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

List<Id> stdCaseIds = new List<Id>();
Case first = new Case(AccountId = contoso.Id, Subject = 'Outage - Contoso Retail', Priority = 'High', Status = 'New');
insert first;
stdCaseIds.add(first.Id);

Integer made = 1;
for (Integer i = 1; i < stdIds.size(); i++) {
    if (made >= 60) break;
    cb.add(new Case(AccountId = stdIds[i], Subject = 'Request - ' + stdNames[i], Priority = 'Medium', Status = 'New'));
    made++;
    if (cb.size() == 50) {
        insert cb;
        for (Case c : cb) stdCaseIds.add(c.Id);
        cb.clear();
    }
}
if (!cb.isEmpty()) {
    insert cb;
    for (Case c : cb) stdCaseIds.add(c.Id);
    cb.clear();
}

List<String> bands = new List<String>{ 'B1', 'B2', 'B3', 'B4', 'B5', 'B6' };
List<Case> tune = new List<Case>();
for (Integer i = 1; i <= 12; i++) {
    tune.add(new Case(Id = stdCaseIds[i], Priority_Tier__c = bands[Math.mod(i, 6)]));
}
update tune;

System.debug('accounts=' + [SELECT COUNT() FROM Account] + ' cases=' + [SELECT COUNT() FROM Case]);
System.debug('rank0=' + [SELECT COUNT() FROM Case WHERE Priority_Rank__c = 0]);
System.debug('vipcases=' + [SELECT COUNT() FROM Case WHERE Priority_Tier__c = 'A1']);


