# 0011 - Seed realism and hoisting the per-row query

## Change 1 - real account names
The seed previously generated 400 accounts called Standard Co 1..400. Reason was only to make the count obvious; there was no design reason. Replaced with two name pools (20 prefixes x 20 suffixes = 400) plus Contoso Retail as the single breakdown standard.

Standard cases are now selected by collected id rather than a Name LIKE filter, because the names no longer follow a pattern.

## Change 2 - query hoisting
The case loop ran SELECT Name FROM Account WHERE Id = :sid once per standard account, about 59 queries. Stacked on the router ancestry walk, the run peaked at 90 of 100 SOQL with two CLOSE TO LIMIT warnings. It passed, but a larger seed would not.

Fixed by capturing names into a parallel list at insert time. Peak dropped to roughly 35.

## Rule
Never query inside a loop when the rows already exist in memory. Collect the field when the records are created, or query once before the loop into a map.

## Note
The id and name lists are index-aligned, so the loop starts at 1 to skip Contoso, which is stdIds[0] and already has its own case.
