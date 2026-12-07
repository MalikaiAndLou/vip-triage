@IsTest
private class VipCaseRouterTest {
    @TestSetup
    static void setup() {
        Account parent = new Account(Name = 'VIP Parent', VIP__c = true);
        insert parent;
        Account child = new Account(Name = 'VIP Child', ParentId = parent.Id);
        insert child;
        Account grandchild = new Account(Name = 'VIP Grandchild', ParentId = child.Id);
        Account standard = new Account(Name = 'Standard Co');
        insert new List<Account>{ grandchild, standard };
    }

    private static Case caseFor(String name) {
        Account a = [SELECT Id FROM Account WHERE Name = :name LIMIT 1];
        return new Case(Subject = 'test', AccountId = a.Id);
    }

    @IsTest static void childOfVipIsRouted() {
        Test.startTest();
        Case c = caseFor('VIP Child');
        insert c;
        Test.stopTest();
        Case r = [SELECT Priority_Tier__c, VIP_Hold__c, VIP_Source_Account__c FROM Case WHERE Id = :c.Id];
        System.assertEquals('A1', r.Priority_Tier__c);
        System.assertEquals(true, r.VIP_Hold__c);
        System.assertNotEquals(null, r.VIP_Source_Account__c);
    }

    @IsTest static void sourceIsTheVipRootNotTheChild() {
        Account root = [SELECT Id FROM Account WHERE Name = 'VIP Parent' LIMIT 1];
        Test.startTest();
        Case c = caseFor('VIP Grandchild');
        insert c;
        Test.stopTest();
        System.assertEquals(root.Id, [SELECT VIP_Source_Account__c FROM Case WHERE Id = :c.Id].VIP_Source_Account__c);
    }

    @IsTest static void grandchildInheritsThroughChain() {
        Test.startTest();
        Case c = caseFor('VIP Grandchild');
        insert c;
        Test.stopTest();
        System.assertEquals('A1', [SELECT Priority_Tier__c FROM Case WHERE Id = :c.Id].Priority_Tier__c);
    }

    @IsTest static void standardCaseGoesToStandardQueue() {
        Test.startTest();
        Case c = caseFor('Standard Co');
        insert c;
        Test.stopTest();
        Case r = [SELECT Priority_Tier__c, Priority_Rank__c, VIP_Hold__c, OwnerId, VIP_Source_Account__c FROM Case WHERE Id = :c.Id];
        System.assertEquals('B6', r.Priority_Tier__c);
        System.assertEquals(8, r.Priority_Rank__c);
        System.assertEquals(false, r.VIP_Hold__c);
        System.assertNotEquals(null, r.OwnerId);
        System.assertEquals(null, r.VIP_Source_Account__c);
    }

    @IsTest static void breakdownOnVipRanksFirst() {
        Account p = [SELECT Id FROM Account WHERE Name = 'VIP Parent' LIMIT 1];
        p.Breakdown__c = true;
        update p;
        Test.startTest();
        Case c = caseFor('VIP Child');
        insert c;
        Test.stopTest();
        Case r = [SELECT Priority_Rank__c, Breakdown__c, Priority_Tier__c FROM Case WHERE Id = :c.Id];
        System.assertEquals(true, r.Breakdown__c);
        System.assertEquals(0, r.Priority_Rank__c);
        System.assertEquals('A1', r.Priority_Tier__c);
    }

    @IsTest static void breakdownOnStandardRanksAheadOfA1() {
        Account s = [SELECT Id FROM Account WHERE Name = 'Standard Co' LIMIT 1];
        s.Breakdown__c = true;
        update s;
        Test.startTest();
        Case c = caseFor('Standard Co');
        insert c;
        Test.stopTest();
        Case r = [SELECT Priority_Rank__c, Breakdown__c, Priority_Tier__c FROM Case WHERE Id = :c.Id];
        System.assertEquals(0, r.Priority_Rank__c);
        System.assertEquals('B6', r.Priority_Tier__c);
    }

    @IsTest static void manualTierIsPreserved() {
        Test.startTest();
        Case c = caseFor('VIP Child');
        c.Priority_Tier__c = 'B2';
        insert c;
        Test.stopTest();
        Case r = [SELECT Priority_Tier__c, VIP_Hold__c, VIP_Source_Account__c FROM Case WHERE Id = :c.Id];
        System.assertEquals('B2', r.Priority_Tier__c);
        System.assertEquals(true, r.VIP_Hold__c);
        System.assertNotEquals(null, r.VIP_Source_Account__c);
    }

    @IsTest static void manualTierSurvivesSiblingInSameDml() {
        Account a = [SELECT Id FROM Account WHERE Name = 'VIP Child' LIMIT 1];
        Test.startTest();
        insert new List<Case>{
            new Case(Subject = 'manual', AccountId = a.Id, Priority_Tier__c = 'B2'),
            new Case(Subject = 'auto', AccountId = a.Id)
        };
        Test.stopTest();
        Case m = [SELECT Priority_Tier__c, VIP_Hold__c FROM Case WHERE Subject = 'manual'];
        System.assertEquals('B2', m.Priority_Tier__c);
        System.assertEquals('A1', [SELECT Priority_Tier__c FROM Case WHERE Subject = 'auto'].Priority_Tier__c);
    }

    @IsTest static void breakdownOnAncestorReachesStandardChild() {
        Account p = new Account(Name = 'Std Parent');
        insert p;
        Account ch = new Account(Name = 'Std Child', ParentId = p.Id);
        insert ch;
        p.Breakdown__c = true;
        update p;
        Test.startTest();
        Case c = new Case(Subject = 'std child', AccountId = ch.Id);
        insert c;
        Test.stopTest();
        Case r = [SELECT Priority_Rank__c, Breakdown__c, Priority_Tier__c FROM Case WHERE Id = :c.Id];
        System.assertEquals(0, r.Priority_Rank__c);
        System.assertEquals('B6', r.Priority_Tier__c);
    }

    @IsTest static void bulkTwoHundred() {
        Account a = [SELECT Id FROM Account WHERE Name = 'VIP Child' LIMIT 1];
        List<Case> batch = new List<Case>();
        for (Integer i = 0; i < 200; i++) batch.add(new Case(Subject = 'b' + i, AccountId = a.Id));
        Test.startTest();
        insert batch;
        Test.stopTest();
        System.assertEquals(200, [SELECT COUNT() FROM Case WHERE Priority_Tier__c = 'A1']);
    }

    @IsTest static void cascadeStampsDescendants() {
        Account p = new Account(Name = 'Cascade Parent');
        insert p;
        Account c = new Account(Name = 'Cascade Child', ParentId = p.Id);
        insert c;
        Account g = new Account(Name = 'Cascade Grandchild', ParentId = c.Id);
        insert g;
        Test.startTest();
        p.VIP__c = true;
        update p;
        Test.stopTest();
        System.assertEquals(true, [SELECT VIP_Effective__c FROM Account WHERE Id = :c.Id].VIP_Effective__c);
        System.assertEquals(true, [SELECT VIP_Effective__c FROM Account WHERE Id = :g.Id].VIP_Effective__c);
    }

    @IsTest static void cascadeClearsDescendants() {
        Account p = new Account(Name = 'Clear Parent', VIP__c = true);
        insert p;
        Account c = new Account(Name = 'Clear Child', ParentId = p.Id);
        insert c;
        Test.startTest();
        p.VIP__c = false;
        update p;
        Test.stopTest();
        System.assertEquals(false, [SELECT VIP_Effective__c FROM Account WHERE Id = :c.Id].VIP_Effective__c);
    }
}


