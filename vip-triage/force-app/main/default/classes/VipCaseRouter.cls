public with sharing class VipCaseRouter {
    private static final String VIP_QUEUE = 'VIP_Concierge';
    private static final String VIP_TIER = 'A1';

    public static void route(List<Case> newCases) {
        Set<Id> accountIds = new Set<Id>();
        for (Case c : newCases) {
            if (c.AccountId != null && c.Priority_Tier__c == null) accountIds.add(c.AccountId);
        }
        if (accountIds.isEmpty()) return;

        Set<Id> vipAccounts = new Set<Id>();
        for (Account a : [SELECT Id FROM Account WHERE Id IN :accountIds AND VIP_Effective__c = true]) {
            vipAccounts.add(a.Id);
        }
        if (vipAccounts.isEmpty()) return;

        Id queueId = queueId();
        for (Case c : newCases) {
            if (c.AccountId == null || !vipAccounts.contains(c.AccountId)) continue;
            c.Priority_Tier__c = VIP_TIER;
            c.VIP_Hold__c = true;
            c.VIP_Source_Account__c = c.AccountId;
            if (queueId != null) c.OwnerId = queueId;
        }
    }

    private static Id queueId() {
        List<Group> q = [SELECT Id FROM Group WHERE DeveloperName = :VIP_QUEUE AND Type = 'Queue' LIMIT 1];
        return q.isEmpty() ? null : q[0].Id;
    }
}
