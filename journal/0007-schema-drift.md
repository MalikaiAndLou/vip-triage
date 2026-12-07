# 0007 - Account VIP fields missing from live schema

## Date
2026-12-07

## What we ran into
`sf apex run` on the demo seed failed: `Field does not exist: VIP__c on Account`.
`sf data query -q "SELECT Id, VIP__c, VIP_Effective__c FROM Account LIMIT 1"` failed: `No such column 'VIP__c' on entity 'Account'`.

## What we checked
- FieldDefinition via Tooling API returned all three Account fields with EntityDefinition Account.
- Local field metadata files present and well formed.
- Running user is System Administrator, so not FLS.
- `sf sobject describe --sobject Account` wrote 445,519 bytes containing no VIP fields at all.
- `sf project deploy report --use-most-recent` showed 22 of 22 components, 11 of 11 tests passing, completed 2026-12-07T13:54:12Z.

## What we discovered
Fields are visible to the metadata layer but absent from the live object schema. FieldDefinition keeps recently deleted fields under clean names for around fifteen days before they become _del stubs, so a clean name there proves nothing. Describe is authoritative.

## What we learned
- Never verify a field with a FieldDefinition query. Use the object describe or a direct SOQL select.
- A successful deploy with passing tests only proves the fields existed at compile time, not that they still do.
- Pasting two commands on one line glues them together here. One command per paste.
- A deploy that opens a blank CMD window runs outside the console and its output is lost. Use --json in the foreground.

## How we fix it
Foreground redeploy of the Account object, confirm with describe, then the same for Case. If the org rejects the names as in use by deleted fields, rename or purge.

## Status
Open. Not fixed as of this entry.
