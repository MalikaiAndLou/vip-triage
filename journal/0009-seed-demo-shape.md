# Session 2026-12-07 - VIP triage, CLI field-deploy incident

## Goal
Demo-able VIP triage build on the viprouting Developer Edition org, for a Technical Architect application.

## State right now
Org is deliberately EMPTY of project metadata. All 7 custom fields, 5 Apex classes, 2 triggers, the vipQueue LWC and 3 permission sets were deleted from the org and restored to disk from git. Queues are intact and must not be touched: VIP_Concierge, VIP_Supervisor, Standard_Tier1, Standard_Tier2.
Source is complete on disk. Before the deletion the full source deployed clean, 22 of 22 components, 11 of 11 tests passing. Latest commit a7a016d on main. Repo MalikaiAndLou/vip-triage, private.
Org: daniel.cadwell+vip.3a20976b5582@agentforce.com, alias viprouting, id 00DgL00000l7xczUAA.
Working dir: C:\Users\dcadw\projects\Demos in Development\vip-triage\vip-triage. Project is nested one level below the repo root; do not fix that mid-build.

## Root cause, proven
Custom fields deployed through the sf CLI are created in FieldDefinition and visible in Setup, but never appear in the object describe, SOQL or the Apex compiler. Deploys report Created and tests pass against them, then everything breaks afterwards.
Ruled out: field names, object (Account and Contact), org (identical on the demo org), API version (62.0 against a 68.0 org), permissions (System Administrator), edit-and-save in Setup.
What works: a field created by hand in Setup is queryable immediately. The schema service is healthy; the CLI CustomField deploy path is broken on this org.

## Decisions, do not re-argue
1. Create all 7 fields by hand in Setup. Never deploy CustomField again on this org.
2. Keep the field meta files in source as documentation, but exclude CustomField from deploy commands.
3. Deploy code with an explicit metadata list: ApexClass, ApexTrigger, LightningComponentBundle, PermissionSet, Queue.
4. Verify every field with a direct SOQL select. Never trust FieldDefinition or a deploy success.
5. Trigger names are object-first: AccountVipCascade, CaseVipRouting. Class names are VipCascade, VipCaseRouter, VipQueueController plus two test classes.
6. VIP_Inherited__c is a stored checkbox stamped by a re-entrancy-guarded breadth-first trigger, not a formula. VIP_Effective__c is the formula OR(VIP__c, VIP_Inherited__c).
7. SYSTEM_MODE everywhere; FLS is a logged gap, not a bug to fix now.

## Field definitions to recreate by hand
Account, in this order:
- VIP__c, Checkbox, label VIP, default unchecked, Track field history ON
- VIP_Inherited__c, Checkbox, label VIP (Inherited), default unchecked
- VIP_Effective__c, Formula, label VIP (Effective), return type Checkbox, formula OR(VIP__c, VIP_Inherited__c)
Case, in this order:
- Priority_Tier__c, Picklist restricted, label Priority Tier, values A1 A2 B1 B2 B3 B4 B5 B6
- Priority_Rank__c, Formula, label Priority Rank, return type Number, precision 2 scale 0, formula CASE(Priority_Tier__c, "A1", 1, "A2", 2, "B1", 3, "B2", 4, "B3", 5, "B4", 6, "B5", 7, "B6", 8, 99)
- VIP_Hold__c, Checkbox, label VIP Hold, default unchecked
- VIP_Source_Account__c, Lookup to Account, label VIP Source Account, relationship name VIP_Cases, delete constraint SetNull

## Next exact step
Create the three Account fields above in Setup, then verify:
sf data query -o viprouting -q "SELECT Id, VIP__c, VIP_Inherited__c, VIP_Effective__c FROM Account LIMIT 1"
Then the four Case fields, then verify the same way. Only then deploy the code.

## Deploy command to use when fields exist
sf project deploy start -o viprouting --metadata "ApexClass:VipCascade,ApexClass:VipCaseRouter,ApexClass:VipCaseRouterTest,ApexClass:VipQueueController,ApexClass:VipQueueControllerTest,ApexTrigger:AccountVipCascade,ApexTrigger:CaseVipRouting,LightningComponentBundle:vipQueue,PermissionSet:VIP_Coordinator,PermissionSet:VIP_Specialist,PermissionSet:VIP_Supervisor" --wait 30 --test-level RunLocalTests --json

## Do not
- Do not deploy CustomField on this org.
- Do not put angle brackets in PowerShell text.
- Do not paste two commands on one line; they glue together.
- Do not close a here-string with anything except '@ at column one.
- Do not assume a delete batch is atomic: rollbackOnError means one failure rolls back all successes, so delete in small batches that will fully succeed.
- Do not delete a formula field before its source fields.
- Do not trust FieldDefinition for existence.
- Do not use NULLS LAST in Apex SOQL.

## Cleanup owed at the end
Remove the three probe fields still in the org: ZZ_Probe__c and ZZ62_Probe__c on Account, ZZ_UI_Probe__c on Account, ZZ_Probe__c on Contact. Their files are untracked or in the source tree.

## Still to build after the rebuild
Demo data, queue list views sorted on Priority_Rank__c, service console app, vipQueue on the home page, case layout, end-to-end walkthrough, screenshots, deck, demo script.
