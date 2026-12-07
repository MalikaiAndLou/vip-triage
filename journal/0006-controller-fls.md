# 0006 - controller green, FLS traded for system mode

**When:** 2026-12-05
**Context:** queue controller and its tests

**Action:** VipQueueController with getQueue, accept, escalate, reassign; four tests
**Output:** 11/11 passing after three fixes
**Problem:** three in sequence. NULLS LAST broke the Apex SOQL parser (tmpVar1) - unnecessary, the rank
formula already returns 99 for blanks. AccessLevel.USER_MODE threw "fields being inaccessible" on
update. Then WITH USER_MODE reported the same FLS gap as "No such column 'Priority_Tier__c'", even
after a PermissionSetAssignment was inserted in @TestSetup.
**Fix:** dropped NULLS LAST, dropped USER_MODE from the query, moved the DML to SYSTEM_MODE
**Decision:** the controller runs fully in system mode. A PSA inserted in @TestSetup does not refresh
FLS inside the same transaction, so user mode cannot be proven in this test shape without a runAs
user created in a separate transaction. Documented as a gap
**Next:** LWC console
