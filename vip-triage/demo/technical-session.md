---
marp: false
theme: default
paginate: true
size: 16:9
---

# VIP triage - the implementation

For developers. The model, the traps, and the tests that hold it.

---

## One trigger, one traversal

CaseVipRouting is BeforeInsert only and bulk safe at 200 rows.

It walks the account ancestor chain once, collecting ids, then resolves tier and breakdown from that single walk.

No SOQL inside the loop. The seed hoists names for the same reason - the first version of it peaked at 90 of 100 queries.

---

## Two defects the seed found

**Manual tier clobbered.** The router collected ids only from null-tier cases, then rewrote every case on those accounts. A hand-set tier survived only when its case ran in a separate transaction.

**Breakdown did not inherit.** Reading Breakdown__c from the case's own account meant a flag on a root never reached a child.

Both fixed, both pinned: manualTierSurvivesSiblingInSameDml, breakdownOnVipRanksFirst.

---

## Depth, and what it costs

The walk caps at 10 levels. Past that a case tiers as standard and nothing throws - so a twelve-level subsidiary silently ranks as standard, which looks exactly like a routing bug. That is why the cap is written down rather than assumed.

Priority_Rank__c is a formula, so the rank order can't drift away from the flag that drives it.

Breakdown folds into the existing walk. A second traversal was the first attempt and it doubled the query count.

---

## Tests

22 passing, 200-case bulk run, coverage on the router and the controller.

PermissionSetAssignment can't share a transaction with Account setup, so the PSA test lives in its own class.

The queue board's LWC is not asserted anywhere. It's covered by the demo, not by Apex.
