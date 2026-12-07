Account standard = new Account(Name = 'Contoso Retail (Standard)', Industry = 'Retail');
insert standard;

Account vipParent = new Account(Name = 'Northwind Holdings (VIP)', Industry = 'Finance');
insert vipParent;

List<Account> children = new List<Account>{
    new Account(Name = 'Northwind Capital', ParentId = vipParent.Id, Industry = 'Finance'),
    new Account(Name = 'Northwind Logistics', ParentId = vipParent.Id, Industry = 'Transportation')
};
insert children;

Account grandchild = new Account(Name = 'Northwind Capital Partners', ParentId = children[0].Id, Industry = 'Finance');
insert grandchild;

vipParent.VIP__c = true;
update vipParent;

List<Case> cases = new List<Case>{
    new Case(AccountId = vipParent.Id, Subject = 'Wire transfer failed - urgent', Priority = 'High', Status = 'New'),
    new Case(AccountId = vipParent.Id, Subject = 'Statement discrepancy', Priority = 'Medium', Status = 'New'),
    new Case(AccountId = children[0].Id, Subject = 'Covenant breach review', Priority = 'High', Status = 'New'),
    new Case(AccountId = grandchild.Id, Subject = 'KYC refresh overdue', Priority = 'Medium', Status = 'New'),
    new Case(AccountId = standard.Id, Subject = 'Password reset', Priority = 'Low', Status = 'New')
};
insert cases;

cases[1].Priority_Tier__c = 'A2';
update cases[1];

cases[3].VIP_Hold__c = true;
update cases[3];

for (Account a : [SELECT Name, VIP__c, VIP_Inherited__c, VIP_Effective__c FROM Account ORDER BY Name]) {
    System.debug(a.Name + ' vip=' + a.VIP__c + ' inherited=' + a.VIP_Inherited__c + ' effective=' + a.VIP_Effective__c);
}
