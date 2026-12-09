# Short demo - hiring manager and recruiters

Target 13 minutes, hard stop 14. Panel audience, no deep code. The point is judgement, not syntax.
Times are beats, not a cage. If a beat runs long, cut the next one, not the close.

## Before they join
- Browser: VIP-Triage Home bookmark, signed in, on VIP Concierge.
- Second tab: the BDIAIT account record.
- Terminal minimised, not closed. You will need it once at 8:30.
- Deck on slide 1.

## 0:00 - Open, no screen
"Every support org has accounts that must not wait. The work is not spotting them, it is making sure the system treats them that way without a human remembering to. This is a routing model for that, built and tested on a real org."

Say what you will show: hierarchy, routing, breakdown override, and how it was proven.

## 1:30 - Deck slide 2, the model
Two rules. VIP status inherits down the account hierarchy, so one flag on a parent covers a thousand subsidiaries. Breakdown outranks everything, including VIP. Everything else is standard and ranks last.

## 3:00 - Screen, VIP Concierge board
"Twenty-one cases, ordered by rank, no manual sorting." Point at the Breakdown chips. Open one case.

Show the record: tier A1, rank 0, hold on, source account BDIAIT - not the site the case sits on, the root that caused it.

## 5:00 - Standard Tier 1
Switch tab. "Same board, standard work." Contoso Retail sits at the top, ahead of fifty-nine standard cases, because it is in breakdown and they are not.

"An outage on a small account outranks routine VIP work. That ordering is the product."

## 6:30 - Accept and escalate
Accept the Contoso case: ownership moves, hold clears. Escalate a VIP case: it moves to VIP Supervisor. Two clicks, no training needed.

## 8:00 - Terminal, the honest part
Open the terminal. "The build hit a real fault. Custom fields deployed through the CLI appeared in Setup but never reached the compiler. It took a night to prove, and it is written up."

State the fault plainly: fields deployed through the CLI appeared in Setup but never reached describe, SOQL or the compiler. Deploys said Created, tests passed, then everything downstream broke.

8:30 - show what was ruled out. `Get-Content ..\journal\0008-cli-field-deploys-dead.md`. Field names, both objects, a second org, API version, permissions, edit-and-save - each tested and eliminated. "Six hypotheses, six negatives. That is the work."

9:00 - show the decision. Same file, the decisions section. Fields created by hand, CustomField banned from every deploy command, every field verified by direct SOQL instead of trusting a deploy message.

9:30 - show it held. `git log --oneline -3`, then `Get-ChildItem ..\journal`. Eight written records, each a fault and its resolution. "The workaround is cheap. The write-up is what stops the next person losing the same night."

If asked why not just use the UI for everything: cost and repeatability. Hand-built fields do not travel between orgs, which is why the meta files stay in source as documentation even though they are never deployed.

## 10:00 - Deck slide 4, evidence
Twenty-two tests, zero failures. Two hundred case bulk test. Ten-level depth cap, documented rather than hidden. Every field verified by direct query, never by a deploy message.

## 11:30 - Close
"Three decisions worth arguing about: hierarchy over manual tagging, Apex over flow because the walk needs assertions, and a dedicated tier field rather than overloading Priority. Happy to defend any of them."

Stop talking. Let them ask.

## If it breaks
- Board blank: Ctrl+Shift+R. Still blank, go to the deck and talk the model from slide 2.
- Queue empty: the seed is one command, run it live, it takes twenty seconds.
- Org down: deck only. Never debug in front of them for more than a minute.

## Do not
- Do not open the Apex unless asked. Offer it.
- Do not apologise for the CLI fault. It is the strongest evidence in the run.
- Do not exceed 14 minutes.


