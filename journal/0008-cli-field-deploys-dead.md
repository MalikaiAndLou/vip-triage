# 0008 - CLI field deploys create dead fields on this org

## Date
2026-12-07

## What we ran into
Every custom field deployed through the sf CLI appeared in FieldDefinition and in Setup, but never appeared in the object describe, SOQL or the Apex compiler. Deploys reported Created, tests passed, columns never built.

## What we ruled out
- Names: a brand-new field (ZZ_Probe__c) never deleted failed the same way.
- Object: Account and Contact both failed.
- Org: deployed the same probe to the demo org, identical failure.
- API version: deployed at 62.0 against a 68.0 org, identical failure.
- Permissions: running user is System Administrator.
- Edit-and-save in Setup on a CLI-created field: did not repair it.

## What works
A field created by hand in Setup (ZZ_UI_Probe__c) is queryable immediately. The schema service is healthy; the CLI deploy path is what is broken.

## What we learned
On this org, trust the UI for CustomField creation and use the CLI for everything else. Verify any field with a direct SOQL select, never with FieldDefinition and never with a deploy success.

## How we fix it
Delete the code, permission sets and fields in dependency order, hand-create the seven fields in Setup, then deploy only Apex, triggers, LWC, permission sets and queues.

## Status
In progress.
