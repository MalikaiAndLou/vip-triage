# 0009 - Demo seed: shape, order, and why

## What this is
seed-demo.apex builds the demo dataset for vip-triage. It is anonymous Apex, run with sf apex run --file. It wipes Cases and Accounts first, so it is rerunnable.

## Shape
- 401 standard accounts: 400 from two name pools (20 prefixes x 20 suffixes) plus Contoso Retail
- Standard cases are selected by collected id, not a Name filter, because the pooled names follow no pattern
- 3 VIP roots: BDIAIT, Meridian Freight, Halcyon Health
- 3 divisions under each root (9 total), 3 sites under each division (27 total)
- VIP__c flipped on the roots only after the whole tree exists
- Breakdown__c set on BDIAIT Div 1 after the tree exists, and on Contoso Retail at insert
- Cases: 3 on the roots, 9 on divisions, 9 on sites, 60 on standards, then 12 of the standard cases given B1..B6 in rotation
- Totals: 440 accounts, 81 cases, 5 at rank 0, 21 at A1

## Why 5 at rank 0
Breakdown inherits down the hierarchy, so the flag on BDIAIT Div 1 puts that division and its 3 sites at rank 0, and Contoso Retail is there on its own flag. That is five at rank 0: four VIP and one standard. The root and the Div 2 and Div 3 branches stay A1 by inheritance, so rank 0 reads as one incident rather than a subtree outage, and the standard case still sits above every VIP case - the demo point.

## Order rules
- Children before the VIP flag. The cascade walks descendants, so they have to exist before the walk runs.
- Breakdown before cases. The router reads breakdown from the account or any ancestor, so setting it later only affects cases created afterwards.
- Standard accounts, then the tree, then cases. Nothing depends on the order between those three, it just keeps the counters readable.

## Chunking
Account inserts chunk at 100 rows, case inserts at 50. The transaction ceilings are 150 DML statements, 10,000 DML rows and 100 SOQL. A flat 440-row insert fits, but flat case inserts do not once the router ancestry walk is stacked on top.

## Two defects found while writing this
1. Manual tier clobbered. The router collected account ids only from null-tier cases, then rewrote every case on those accounts. A hand-set tier survived only when its case ran in a separate transaction. Fixed by collecting all account ids and assigning the tier only when null. Covered by manualTierSurvivesSiblingInSameDml.
2. Breakdown did not inherit. The router read Breakdown__c from the case's own account only, so a breakdown on a VIP root never reached a child. Fixed by folding the breakdown flag into the existing ancestor walk. Covered by breakdownOnVipRanksFirst and breakdownOnAncestorReachesStandardChild.

## Tiering model
- A tier: VIP-effective accounts, direct or inherited. Router stamps A1, VIP_Hold true, VIP_Source_Account__c = the VIP root.
- B tier: everything else. Router stamps B6, Standard_Tier1, no hold, source null.
- Breakdown outranks everything. Priority_Rank__c is IF(Breakdown__c, 0, CASE(...)), so a B account in breakdown sits ahead of an A1.

## Known gaps
- Clearing Breakdown__c does not re-stamp existing cases, only new ones.
- Priority_Rank__c is a formula. Queue list views must sort it ascending for rank 0 to lead.
- Router ancestry and cascade both cap at 10 levels.
- Breakdown on a root buries a single-incident story under a whole subtree. Moving the flag down to one division drops rank 0 from 14 to 5, or to 4 if the standard breakdown case is dropped as well. Taken 2026-12-10: flag moved to BDIAIT Div 1, Contoso kept.

## Failure modes hit
- SELECT Id only, then reading a.Name. Always select the fields you read.

## Rerun
Anonymous Apex is one transaction. Any error rolls back every insert, so a failed run leaves the org untouched. Wipe-then-build means a rerun is safe but reshuffles ids.

## Verification
The run prints accounts=, cases=, rank0= and vipcases=. Expected 440, 81, 5, 21.

## Amended 2026-12-10
Naming, account total and verification figure updated to match 0011. File rewritten clean after a PowerShell here-string wrapper was saved into it by mistake. The 14-to-4 figure in Known gaps corrected to 5 with the conditional.