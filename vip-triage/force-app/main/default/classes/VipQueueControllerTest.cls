@IsTest
private class VipQueueControllerTest {
    @TestSetup
    static void setup() {
        Account vip = new Account(Name = 'VIP Co', VIP__c = true);
        insert vip;
        insert new List<Case>{
            new Case(Subject = 'a', AccountId = vip.Id),
            new Case(Subject = 'b', AccountId = vip.Id)
        };
    }

    @IsTest static void queueReturnsRoutedCases() {
        Test.startTest();
        List<VipQueueController.Row> rows = VipQueueController.getQueue();
        Test.stopTest();
        System.assertEquals(2, rows.size());
        System.assertEquals('A1', rows[0].tier);
    }

    @IsTest static void acceptTakesOwnership() {
        Id caseId = [SELECT Id FROM Case LIMIT 1].Id;
        Test.startTest();
        VipQueueController.accept(caseId);
        Test.stopTest();
        Case c = [SELECT OwnerId, VIP_Hold__c FROM Case WHERE Id = :caseId];
        System.assertEquals(UserInfo.getUserId(), c.OwnerId);
        System.assertEquals(false, c.VIP_Hold__c);
    }

    @IsTest static void escalateMovesToSupervisor() {
        Id caseId = [SELECT Id FROM Case LIMIT 1].Id;
        Test.startTest();
        VipQueueController.escalate(caseId);
        Test.stopTest();
        Id owner = [SELECT OwnerId FROM Case WHERE Id = :caseId].OwnerId;
        System.assertEquals('VIP_Supervisor', [SELECT DeveloperName FROM Group WHERE Id = :owner].DeveloperName);
    }

    @IsTest static void reassignMovesQueue() {
        Id caseId = [SELECT Id FROM Case LIMIT 1].Id;
        Test.startTest();
        VipQueueController.reassign(caseId, 'Standard_Tier1');
        Test.stopTest();
        Id owner = [SELECT OwnerId FROM Case WHERE Id = :caseId].OwnerId;
        System.assertEquals('Standard_Tier1', [SELECT DeveloperName FROM Group WHERE Id = :owner].DeveloperName);
    }

    @IsTest static void worksWithSpecialistPermissionSet() {
        Test.startTest();
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'VIP_Specialist'];
        insert new PermissionSetAssignment(AssigneeId = UserInfo.getUserId(), PermissionSetId = ps.Id);
        Test.stopTest();
        System.assertEquals(2, VipQueueController.getQueue().size());
    }
}
