public with sharing class VipCascade {
    private static Boolean running = false;

    public static void handle(List<Account> newAccs, Map<Id, Account> oldMap) {
        if (running) return;
        running = true;
        try {
            Set<Id> selfStamp = new Set<Id>();
            Set<Id> cascadeRoots = new Set<Id>();
            for (Account a : newAccs) {
                if (oldMap == null) {
                    if (a.ParentId != null) selfStamp.add(a.Id);
                    if (a.VIP__c) cascadeRoots.add(a.Id);
                } else {
                    Account old = oldMap.get(a.Id);
                    if (old.ParentId != a.ParentId && a.ParentId != null) selfStamp.add(a.Id);
                    if (old.VIP__c != a.VIP__c) cascadeRoots.add(a.Id);
                }
            }
            if (!selfStamp.isEmpty()) stampFromParent(selfStamp);
            if (!cascadeRoots.isEmpty()) descend(cascadeRoots);
        } finally {
            running = false;
        }
    }

    private static void stampFromParent(Set<Id> ids) {
        Set<Id> parentIds = new Set<Id>();
        List<Account> rows = [SELECT Id, ParentId, VIP_Inherited__c FROM Account WHERE Id IN :ids];
        for (Account a : rows) {
            if (a.ParentId != null) parentIds.add(a.ParentId);
        }
        if (parentIds.isEmpty()) return;
        Map<Id, Account> parents = new Map<Id, Account>([
            SELECT Id, VIP_Effective__c FROM Account WHERE Id IN :parentIds
        ]);
        List<Account> updates = new List<Account>();
        for (Account a : rows) {
            Account p = parents.get(a.ParentId);
            Boolean should = p != null && p.VIP_Effective__c == true;
            if (a.VIP_Inherited__c != should) {
                a.VIP_Inherited__c = should;
                updates.add(a);
            }
        }
        if (!updates.isEmpty()) update updates;
    }

    private static void descend(Set<Id> frontier) {
        Integer depth = 0;
        while (!frontier.isEmpty() && depth < 10) {
            Map<Id, Account> parents = new Map<Id, Account>([
                SELECT Id, VIP_Effective__c FROM Account WHERE Id IN :frontier
            ]);
            List<Account> kids = new List<Account>();
            for (Account child : [
                SELECT Id, ParentId, VIP_Inherited__c FROM Account WHERE ParentId IN :frontier
            ]) {
                Account p = parents.get(child.ParentId);
                Boolean should = p != null && p.VIP_Effective__c == true;
                if (child.VIP_Inherited__c != should) {
                    child.VIP_Inherited__c = should;
                    kids.add(child);
                }
            }
            if (kids.isEmpty()) return;
            update kids;
            Set<Id> next = new Set<Id>();
            for (Account k : kids) next.add(k.Id);
            frontier = next;
            depth++;
        }
    }
}
