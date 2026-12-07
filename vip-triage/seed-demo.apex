// Demo seed for VIP triage walkthrough
Account vip = new Account(Name='Northwind Logistics', Industry='Transportation',
    BillingStreet='4400 W 47th St', BillingCity='Chicago', BillingState='IL', BillingPostalCode='60632',
    Phone='312-555-0100', VIP__c=true, Website='northwind-logistics.example');
insert vip;

Account child = new Account(Name='Northwind Freight Brokerage', ParentId=vip.Id, Industry='Transportation',
    BillingCity='Chicago', BillingState='IL', Phone='312-555-0110');
insert child;

Account grandchild = new Account(Name='Northwind Cold Chain', ParentId=child.Id, Industry='Transportation',
    BillingCity='Joliet', BillingState='IL');
insert grandchild;

Account std = new Account(Name='Contoso Retail Group', Industry='Retail',
    BillingStreet='900 Congress Ave', BillingCity='Austin', BillingState='TX', BillingPostalCode='78701',
    Phone='512-555-0180');
insert std;

Contact c1 = new Contact(FirstName='Marta', LastName='Alvarez', AccountId=vip.Id,
    Title='Logistics Director', Email='marta.alvarez@northwind.example', Phone='312-555-0142');
Contact c2 = new Contact(FirstName='Daniel', LastName='Okafor', AccountId=child.Id,
    Title='Freight Ops Manager', Email='daniel.okafor@northwind.example', Phone='312-555-0155');
Contact c3 = new Contact(FirstName='Kate', LastName='Brennan', AccountId=std.Id,
    Title='Store Systems Lead', Email='kate.brennan@contoso.example', Phone='512-555-0193');
insert new List<Contact>{ c1, c2, c3 };

List<Case> cases = new List<Case>();
cases.add(new Case(Subject='Reefer container held at Chicago yard', AccountId=vip.Id, ContactId=c1.Id,
    Status='New', Origin='Phone', Type='Problem',
    Description='Driver refused load, temp log shows 34F for six hours. Customer wants escalation.'));
cases.add(new Case(Subject='Missed pickup window on 12 pallets', AccountId=vip.Id, ContactId=c1.Id,
    Status='New', Origin='Email', Type='Problem',
    Description='Carrier no-showed. Production line down at destination.'));
cases.add(new Case(Subject='Freight bill double-billed', AccountId=child.Id, ContactId=c2.Id,
    Status='New', Origin='Web', Type='Question',
    Description='Two invoices for the same PRO number.'));
cases.add(new Case(Subject='Cold chain sensor offline at Joliet', AccountId=grandchild.Id,
    Status='New', Origin='Phone', Type='Problem',
    Description='No telemetry for 14 hours on a live shipment.'));

Id stdQueue = [SELECT Id FROM Group WHERE DeveloperName='Standard_Tier1' AND Type='Queue' LIMIT 1].Id;
cases.add(new Case(Subject='Password reset on portal', AccountId=std.Id, ContactId=c3.Id,
    Status='New', Origin='Web', Type='Question', Priority_Tier__c='B3', OwnerId=stdQueue,
    Description='Cannot log in after SSO cutover.'));
cases.add(new Case(Subject='Request for copy of 2025 invoices', AccountId=std.Id, ContactId=c3.Id,
    Status='New', Origin='Email', Type='Question', Priority_Tier__c='B4', OwnerId=stdQueue,
    Description='Finance needs copies for audit.'));
insert cases;

System.debug('VIP account effective: ' + vip.VIP__c);
System.debug('Child inherited: ' + [SELECT VIP_Inherited__c FROM Account WHERE Id=:child.Id].VIP_Inherited__c);
System.debug('Grandchild inherited: ' + [SELECT VIP_Inherited__c FROM Account WHERE Id=:grandchild.Id].VIP_Inherited__c);
for (Case c : [SELECT Subject, Priority_Tier__c, Priority_Rank__c, VIP_Hold__c, Owner.Name FROM Case ORDER BY Priority_Rank__c]) {
    System.debug(c.Priority_Rank__c + ' | ' + c.Priority_Tier__c + ' | ' + c.VIP_Hold__c + ' | ' + c.Owner.Name + ' | ' + c.Subject);
}
