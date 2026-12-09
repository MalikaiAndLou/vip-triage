# $h = @'

# \# 0009 - Demo seed: shape, order, and why

# 

# \## What this is

# seed-demo.apex builds the demo dataset for vip-triage. It is anonymous Apex, run with sf apex run --file. It wipes Cases and Accounts first, so it is rerunnable.

# 

# \## Shape

# \- 400 standard accounts, Standard Co 1..400

# \- 3 VIP roots: BDIAIT (breakdown true at insert), Meridian Freight, Halcyon Health

# \- 3 divisions under each root (9 total), 3 sites under each division (27 total)

# \- VIP\_\_c flipped on the roots only after the whole tree exists

# \- Breakdown\_\_c set on Standard Co 1

# \- Cases: 3 on the roots, 9 on divisions, 9 on sites, 60 on standards, then 12 of the standard cases given B1..B6 in rotation

# \- Totals: 439 accounts, 81 cases, 14 at rank 0, 21 at A1

# 

# \## Why 14 at rank 0

# Breakdown inherits down the hierarchy, so the flag on BDIAIT puts its whole subtree at rank 0: root, 3 divisions, 9 sites, plus Standard Co 1. Thirteen of the fourteen are VIP cases and one is standard. That is the demo point - the standard one sits above every VIP case.

# 

# \## Order rules

# \- Children before the VIP flag. The cascade walks descendants, so they have to exist before the walk runs.

# \- Breakdown before cases. The router reads breakdown from the account or any ancestor, so setting it later only affects cases created afterwards.

# \- Standard accounts, then the tree, then cases. Nothing depends on the order between those three, it just keeps the counters readable.

# 

# \## Chunking

# Account inserts chunk at 100 rows, case inserts at 50. The transaction ceilings are 150 DML statements, 10,000 DML rows and 100 SOQL. A flat 439-row insert fits, but flat case inserts do not once the router ancestry walk is stacked on top.

# 

# \## Two defects found while writing this

# 1\. Manual tier clobbered. The router collected account ids only from null-tier cases, then rewrote every case on those accounts. A hand-set tier survived only when its case ran in a separate transaction. Fixed by collecting all account ids and assigning the tier only when null. Covered by manualTierSurvivesSiblingInSameDml.

# 2\. Breakdown did not inherit. The router read Breakdown\_\_c from the case's own account only, so a breakdown on a VIP root never reached a child. Fixed by folding the breakdown flag into the existing ancestor walk. Covered by breakdownOnVipRanksFirst and breakdownOnAncestorReachesStandardChild.

# 

# \## Tiering model

# \- A tier: VIP-effective accounts, direct or inherited. Router stamps A1, VIP\_Hold true, VIP\_Source\_Account\_\_c = the VIP root.

# \- B tier: everything else. Router stamps B6, Standard\_Tier1, no hold, source null.

# \- Breakdown outranks everything. Priority\_Rank\_\_c is IF(Breakdown\_\_c, 0, CASE(...)), so a B account in breakdown sits ahead of an A1.

# 

# \## Known gaps

# \- Clearing Breakdown\_\_c does not re-stamp existing cases, only new ones.

# \- Priority\_Rank\_\_c is a formula. Queue list views must sort it ascending for rank 0 to lead.

# \- Router ancestry and cascade both cap at 10 levels.

# \- Breakdown on a root buries a single-incident story under a whole subtree. Moving the flag down to one division drops rank 0 from 14 to 4.

# 

# \## Failure modes hit

# \- SELECT Id only, then reading a.Name. Always select the fields you read.

# 

# \## Rerun

# Anonymous Apex is one transaction. Any error rolls back every insert, so a failed run leaves the org untouched. Wipe-then-build means a rerun is safe but reshuffles ids.

# 

# \## Verification

# The run prints accounts=, cases=, rank0= and vipcases=. Expected 439, 81, 14, 21.

# '@

# $h | Set-Content -Path "..\\journal\\0009-seed-demo-shape.md" -Encoding ascii

# Get-Content "..\\journal\\0009-seed-demo-shape.md" -TotalCount 6

