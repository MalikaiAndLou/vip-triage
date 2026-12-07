# 0004 - circular formula, cascade moved to a trigger

**When:** 2026-12-05
**Context:** grandchild did not inherit VIP; grandchild test failed with null tier

**Action:** VIP_Inherited__c was a formula reading Parent.VIP__c, then Parent.VIP_Effective__c
**Output:** "Formula cannot use another formula field that directly or indirectly refers to itself.
Account.VIP_Inherited__c -> Account.VIP_Effective__c -> Account.VIP_Inherited__c"
**Problem:** two problems stacked. Parent.VIP__c only carries the parent's own flag, so nothing
cascaded past one level. Reading Parent.VIP_Effective__c to fix that made the pair circular.
**Fix:** VIP_Inherited__c became a stored checkbox stamped by AccountVipCascade; VIP_Effective__c stays
a formula over two plain fields. Cascade also had to stamp a newly inserted child from its parent,
not just walk downward.
**Decision:** stored field plus trigger, because formulas cannot self-reference through a chain.
Static `running` guard stops re-entry. Breadth-first per level, so one DML per level not per record.
Depth capped at 10.
**Also learned:** formula fields cannot be converted to another type - delete and recreate. Deleting a
referenced field requires deleting the referencing class first. Salesforce leaves _del stub fields for
15 days, so the original API names stay free.
**Next:** LWC queue console
