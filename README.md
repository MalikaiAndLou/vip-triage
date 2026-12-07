# VIP Triage for Service Cloud

Routes cases from VIP customers, and from every subsidiary of a VIP customer, straight to a concierge queue at the top priority, and gives the concierge team a ranked console to work them from.

Built on a Salesforce Developer Edition org with Apex, a Lightning Web Component and source-tracked metadata (Salesforce DX).

## The problem

A VIP customer calls and lands in the same queue as everyone else, behind retail traffic, with a generalist agent. The company that spends the most gets the slowest answer.

Three things were missing:

1. **No single VIP flag.** Agents marked records by hand, case by case.
2. **No inheritance.** A subsidiary of a VIP parent was treated as a stranger.
3. **No usable priority scale.** High / Medium / Low cannot order VIP work against itself, let alone above standard work.

## What it does

| Piece | What it does |
|---|---|
| `Account.VIP__c` | Set once, on the parent account |
| `Account.VIP_Inherited__c` | Stamped down the whole account hierarchy by `VipCascade` |
| `Account.VIP_Effective__c` | Formula: own flag OR inherited. Routing reads only this |
| `Case.Priority_Tier__c` | A1/A2 for VIP, B1 to B6 for standard work |
| `Case.Priority_Rank__c` | Numeric sort key (1 to 8, blank = 99), because picklists sort alphabetically |
| `VipCaseRouter` (before insert) | VIP account: tier A1, owner VIP Concierge queue, `VIP_Hold__c` true, source account stamped. A tier set by hand is never overwritten |
| `vipQueue` LWC | The concierge console: live queue sorted by rank then age, with Accept, Escalate and Send to Tier 1 actions |
| `VipQueueController` | Apex behind the console: `getQueue`, `accept`, `escalate`, `reassign` |

### Who can do what

| Permission set | Can | Cannot |
|---|---|---|
| VIP Coordinator | Open cases for their accounts | Set the VIP flag |
| VIP Specialist | Work the concierge queue, edit cases | Change the tier |
| VIP Supervisor | Set the VIP flag, take escalations | |

The VIP flag is the expensive decision, so it sits with a supervisor.

Queues: VIP Concierge, VIP Supervisor, Standard Tier 1, Standard Tier 2.

## Design decisions and what they cost

**Formulas could not cascade.** Inheritance wanted to read the parent's *effective* value, which makes the two fields circular, and Salesforce rejects that. Inheritance is a stored field stamped by a trigger instead.
*Cost:* a trigger on Account, a re-entry guard, and a depth cap of 10 levels. The cascade walks breadth-first, one DML per level rather than per record, and a new child account is stamped from its parent on insert.

**A trigger, not a Flow.** An earlier build lost four Flow versions to this same kind of conditional routing. Before-insert Apex does it in one pass with no second DML.

**A custom priority field, not the standard one.** Standard picklists are shared across objects and awkward to ship as metadata.
*Cost:* standard Priority is decorative unless someone wires it.

## Tests

11 Apex test methods, all passing. They cover:

- inheritance through several levels of the hierarchy
- a manually set tier surviving routing
- bulk insert of 200 cases
- cascade on set and on clear
- each controller action

## Known gaps (on purpose, and written down)

- **The controller runs in system mode.** Field-level security is not enforced on read or write. User mode could not be proven in the test shape used, because a permission set assigned in `@TestSetup` does not refresh FLS in the same transaction. The fix is a `runAs` user created in a separate transaction.
- **No CTI or IVR.** Voice bypass is simulated, not real.
- **No true pinning.** A sorted queue is not a lock, and an agent can sort around it.
- **No Omni-Channel skills on this edition,** so "skill-based" routing is queue-based.
- **No entitlements or milestones yet.**
- **Queue membership is manual.** Queue names are resolved at runtime.

## Deploying it

```bash
cd vip-triage
sf org login web --alias viprouting
sf project deploy start --target-org viprouting
sf apex run test --target-org viprouting --code-coverage --result-format human
sf org assign permset --name VIP_Supervisor --target-org viprouting
```

Then add the **vipQueue** component to a Lightning app or home page, and add users to the queues.

## Repo layout

```
docs/design-notes.md   the full design write-up
journal/               numbered build log: what broke, why, and what was decided
vip-triage/            the Salesforce DX project (force-app/main/default)
```

## Author

Daniel Cadwell. Built as a portfolio piece for Salesforce technical roles.
