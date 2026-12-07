# VIP triage - design notes

## The problem

A VIP customer calls. Their IVR path is the same as everyone else's, so they queue behind
retail traffic and get a generalist. The company that spends the most gets the slowest
answer.

Three things are missing:

1. No way to mark a customer as VIP without marking the record by hand, every time
2. No inheritance - a subsidiary of a VIP parent is treated as a stranger
3. No priority vocabulary finer than High/Medium/Low, so VIP work cannot be ordered against
   itself, let alone above standard work

## What this does about it

- `VIP__c` on Account, set once on the parent
- `VIP_Inherited__c` stamped down the hierarchy by `VipCascade`, so subsidiaries and their
  subsidiaries inherit
- `VIP_Effective__c` = own flag OR inherited. Routing reads only this
- A `Priority_Tier__c` scale of A1/A2 then B1-B6, with `Priority_Rank__c` as a numeric sort
  key because picklists sort alphabetically
- `VipCaseRouter` runs before insert: VIP account, so A1, so the concierge queue, so
  `VIP_Hold__c` true
- The queue sorts on rank, so A1 sits at the top and stays there

## Decisions and what they cost

**Formulas could not cascade.** `VIP_Inherited__c` wanted to read the parent's effective
value, which makes the pair circular - Salesforce rejects it. So inheritance is a stored
field stamped by a trigger. Cost: a trigger on Account, a re-entry guard, and a depth cap.

**A trigger, not a Flow.** Dispatch journal 0014 lost four Flow versions to this same
conditional routing. Before-insert Apex does it in one pass with no second DML.

**Custom priority field, not the standard one.** Standard picklists are shared across
objects and awkward to ship as metadata. Cost: the standard Priority is now decorative
unless someone wires it.

**Permission split.** A coordinator can open a case but not promote an account to VIP. A
specialist can work a case but not re-tier it. The flag is the expensive decision, so it
sits with a supervisor.

## Where it is weak

- Controller runs in system mode. FLS is not enforced on read or write
- No CTI, no IVR. Voice is not actually bypassed, it is simulated
- No true pinning. A sorted list view is not a lock, and an agent can sort around it
- No Omni-Channel skills on this edition, so "skill-based" is queue-based
- No entitlement or milestone enforcement yet
- Queue names are resolved at runtime; queue membership is still manual

## Status

Deployed: account fields, case fields, three queues plus supervisor, three permission sets,
cascade trigger, routing trigger, queue controller.

11 test methods green, covering inheritance depth, manual-tier preservation, bulk 200,
cascade set and clear, and each controller action.

Not started: the LWC queue console.
