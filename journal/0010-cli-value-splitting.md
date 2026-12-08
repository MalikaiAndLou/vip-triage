# 0010 - sf data update record splits values on spaces

## Symptom
sf data update record -o viprouting -s Account -i 001gL00002HVNS9QAP -v "Name=Contoso Retail"
Error (1): Malformed key=value pair for value: Retail.

## Cause
The --values flag is parsed as a list of key=value tokens separated on whitespace. The double quotes make PowerShell hand over one argument, but the CLI re-splits the received string at the space. It ends up with two tokens, Name=Contoso and Retail. The second has no equals sign, hence the malformed-pair error naming Retail.

## What this is not
Not VS Code. The terminal only forwards the argument; the same quoting fails in any shell. Not an org fault, not permissions, not the field-deploy incident from 0008.

## Workaround used
Anonymous Apex, which carries the literal inside the code instead of through an argument parser:
update new Account(Id = '001gL00002HVNS9QAP', Name = 'Contoso Retail');
update new Case(Id = '500gL00001lrq3eQAA', Subject = 'Outage - Contoso Retail');

## Rule
Any --values argument containing a space is suspect. Single-token values work. For anything with a space, use anonymous Apex or the UI.

## Loose ends
rename.apex is throwaway scratch. Delete it or leave it untracked.
