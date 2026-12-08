@IsTest
private class VipQueueCoverageTest {
    @TestSetup
    static void setup() {
        insert new List<Account>{
            new Account(Name = 'Cov Standard'),
            new Account(Name = 'Cov Vip', VIP__c = true)
        };
    }

    @IsTest static void optionsReturnTheFourQueues() {
        Test.startTest();
        List<VipQueueController.QueueOption> o = VipQueueController.getQueueOptions();
        Test.stopTest();
        System.assertEquals(4, o.size());
    }

    @IsTest static void standardQueueReturnsRoutedRows() {
        Account a = [SELECT Id FROM Account WHERE Name = 'Cov Standard'];
        Case c = new Case(Subject = 'std', AccountId = a.Id, Priority_Tier__c = 'B6');
        insert c;
        Test.startTest();
        VipQueueController.escalate(c.Id);
        List<VipQueueController.Row> r = VipQueueController.getQueueFor('Standard_Tier2');
        Test.stopTest();
        System.assertEquals(1, r.size());
        System.assertEquals('B6', r[0].tier);
    }

    @IsTest static void unknownQueueReturnsEmpty() {
        Test.startTest();
        List<VipQueueController.Row> r = VipQueueController.getQueueFor('NoSuchQueue');
        Test.stopTest();
        System.assertEquals(0, r.size());
    }

    @IsTest static void escalateStandardLandsInTier2() {
        Account a = [SELECT Id FROM Account WHERE Name = 'Cov Standard'];
        Case c = new Case(Subject = 'std2', AccountId = a.Id, Priority_Tier__c = 'B6');
        insert c;
        Test.startTest();
        VipQueueController.escalate(c.Id);
        Test.stopTest();
        Case r = [SELECT OwnerId FROM Case WHERE Id = :c.Id];
        System.assertEquals('Standard Tier 2', [SELECT Name FROM Group WHERE Id = :r.OwnerId].Name);
    }

    @IsTest static void reassignToMissingQueueThrows() {
        Account a = [SELECT Id FROM Account WHERE Name = 'Cov Standard'];
        Case c = new Case(Subject = 'std3', AccountId = a.Id, Priority_Tier__c = 'B6');
        insert c;
        Boolean threw = false;
        Test.startTest();
        try {
            VipQueueController.reassign(c.Id, 'NoSuchQueue');
        } catch (AuraHandledException e) {
            threw = true;
        }
        Test.stopTest();
        System.assert(threw);
    }
}
