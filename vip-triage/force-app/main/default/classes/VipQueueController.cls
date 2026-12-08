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

    public class QueueOption {
        @AuraEnabled public String label;
        @AuraEnabled public String value;
    }

    @AuraEnabled(cacheable=true)
    public static List<Row> getQueue() {
        return getQueueFor('VIP_Concierge');
    }

    @AuraEnabled(cacheable=true)
    public static List<Row> getQueueFor(String queueName) {
        List<Row> out = new List<Row>();
        Id qId = queueId(queueName);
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

    @AuraEnabled(cacheable=true)
    public static List<QueueOption> getQueueOptions() {
        Map<String, String> labels = new Map<String, String>{
            'VIP_Concierge' => 'VIP Concierge',
            'VIP_Supervisor' => 'VIP Supervisor',
            'Standard_Tier1' => 'Standard Tier 1',
            'Standard_Tier2' => 'Standard Tier 2'
        };
        List<QueueOption> out = new List<QueueOption>();
        for (Group g : [SELECT Id, DeveloperName FROM Group WHERE DeveloperName IN :labels.keySet() AND Type = 'Queue']) {
            QueueOption o = new QueueOption();
            o.value = g.DeveloperName;
            o.label = labels.get(g.DeveloperName);
            out.add(o);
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
        Case c = [SELECT Priority_Tier__c FROM Case WHERE Id = :caseId];
        String target = c.Priority_Tier__c != null && c.Priority_Tier__c.startsWith('A')
            ? 'VIP_Supervisor'
            : 'Standard_Tier2';
        Id qId = queueId(target);
        if (qId == null) throw new AuraHandledException('Queue not found: ' + target);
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
