public with sharing class VipQueueController {
    public class Row {
        @AuraEnabled public Id id;
        @AuraEnabled public String caseNumber;
        @AuraEnabled public String subject;
        @AuraEnabled public String tier;
        @AuraEnabled public Decimal rank;
        @AuraEnabled public String accountName;
        @AuraEnabled public DateTime created;
    }

    @AuraEnabled(cacheable=true)
    public static List<Row> getQueue() {
        List<Row> out = new List<Row>();
        Id qId = queueId('VIP_Concierge');
        if (qId == null) return out;

        List<Case> rows = [
            SELECT Id, CaseNumber, Subject, Priority_Tier__c, Priority_Rank__c,
                   Account.Name, CreatedDate
            FROM Case
            WHERE OwnerId = :qId AND Status = 'New'
            ORDER BY Priority_Rank__c ASC, CreatedDate ASC
            LIMIT 200
        ];

        for (Case c : rows) {
            Row r = new Row();
            r.id = c.Id;
            r.caseNumber = c.CaseNumber;
            r.subject = c.Subject;
            r.tier = c.Priority_Tier__c;
            r.rank = c.Priority_Rank__c;
            r.accountName = c.Account == null ? null : c.Account.Name;
            r.created = c.CreatedDate;
            out.add(r);
        }
        return out;
    }

    @AuraEnabled
    public static void accept(Id caseId) {
        Database.update(new Case(Id = caseId, OwnerId = UserInfo.getUserId(), VIP_Hold__c = false),
            AccessLevel.SYSTEM_MODE);
    }

    @AuraEnabled
    public static void escalate(Id caseId) {
        Id qId = queueId('VIP_Supervisor');
        if (qId == null) throw new AuraHandledException('Supervisor queue not found.');
        Database.update(new Case(Id = caseId, OwnerId = qId), AccessLevel.SYSTEM_MODE);
    }

    @AuraEnabled
    public static void reassign(Id caseId, String queueName) {
        Id qId = queueId(queueName);
        if (qId == null) throw new AuraHandledException('Queue not found: ' + queueName);
        Database.update(new Case(Id = caseId, OwnerId = qId), AccessLevel.SYSTEM_MODE);
    }

    private static Id queueId(String devName) {
        List<Group> q = [SELECT Id FROM Group WHERE DeveloperName = :devName AND Type = 'Queue' LIMIT 1];
        return q.isEmpty() ? null : q[0].Id;
    }
}

