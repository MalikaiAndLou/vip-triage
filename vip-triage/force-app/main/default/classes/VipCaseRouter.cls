public with sharing class VipCaseRouter {
    private static final String VIP_QUEUE = 'VIP_Concierge';
    private static final String STD_QUEUE = 'Standard_Tier1';
    private static final String VIP_TIER = 'A1';
    private static final String STD_TIER = 'B6';

    private class Ancestry {
        Id root;
        Boolean breakdown = false;
    }

    public static void route(List<Case> newCases) {
        Set<Id> accountIds = new Set<Id>();
        for (Case c : newCases) {
            if (c.AccountId != null) accountIds.add(c.AccountId);
        }
        if (accountIds.isEmpty()) return;

        Map<Id, Account> accts = new Map<Id, Account>([
            SELECT Id, VIP_Effective__c FROM Account WHERE Id IN :accountIds
        ]);
        if (accts.isEmpty()) return;

        Set<String> names = new Set<String>{ VIP_QUEUE, STD_QUEUE };
        Map<String, Id> queues = new Map<String, Id>();
        for (Group g : [SELECT Id, DeveloperName FROM Group WHERE DeveloperName IN :names AND Type = 'Queue']) {
            queues.put(g.DeveloperName, g.Id);
        }

        Map<Id, Ancestry> anc = resolve(accountIds);

        for (Case c : newCases) {
            if (c.AccountId == null) continue;
            Account a = accts.get(c.AccountId);
            if (a == null) continue;
            Boolean vip = a.VIP_Effective__c == true;
            if (c.Priority_Tier__c == null) c.Priority_Tier__c = vip ? VIP_TIER : STD_TIER;
            Ancestry an = anc.get(c.AccountId);
            if (an != null && an.breakdown) c.Breakdown__c = true;
            Id q = queues.get(vip ? VIP_QUEUE : STD_QUEUE);
            if (q != null) c.OwnerId = q;
            if (vip) {
                c.VIP_Hold__c = true;
                c.VIP_Source_Account__c = an != null && an.root != null ? an.root : c.AccountId;
            }
        }
    }

    private static Map<Id, Ancestry> resolve(Set<Id> startIds) {
        Map<Id, Id> current = new Map<Id, Id>();
        Map<Id, Ancestry> out = new Map<Id, Ancestry>();
        for (Id i : startIds) {
            current.put(i, i);
            out.put(i, new Ancestry());
        }
        Integer depth = 0;
        while (!current.isEmpty() && depth < 10) {
            Map<Id, Account> rows = new Map<Id, Account>([
                SELECT Id, ParentId, VIP__c, Breakdown__c FROM Account WHERE Id IN :current.values()
            ]);
            Map<Id, Id> next = new Map<Id, Id>();
            for (Id start : current.keySet()) {
                Account a = rows.get(current.get(start));
                if (a == null) continue;
                Ancestry an = out.get(start);
                if (a.Breakdown__c == true) an.breakdown = true;
                if (a.VIP__c == true) {
                    if (an.root == null) an.root = a.Id;
                } else if (a.ParentId != null) {
                    next.put(start, a.ParentId);
                }
            }
            current = next;
            depth++;
        }
        return out;
    }
}
