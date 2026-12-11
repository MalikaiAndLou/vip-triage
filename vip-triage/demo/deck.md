---
marp: false
theme: default
paginate: true
size: 16:9
---

# VIP triage

Inheriting priority down the account hierarchy

---

## Two rules

**VIP inherits.** One flag on a parent covers every subsidiary beneath it.

**Breakdown outranks everything.** Including VIP.

Everything else is standard, and ranks last.

---

![w:1100](shots/04-hierarchy.png)

---

![w:1100](shots/01-console-home.png)

---

![w:1100](shots/02-standard-queue.png)

---

![w:1100](shots/03-case-record.png)

---

## The fault worth showing

Custom fields deployed through the CLI appeared in Setup.

They never reached SOQL, or the compiler.

Six hypotheses tested and eliminated. Hand-built fields. A written rule.

---

![w:1100](shots/06-journal.png)

---

## Evidence

22 tests, 0 failures

200-case bulk test

10-level depth cap, documented not hidden

Every field verified by direct query

---

![w:1100](shots/05-tests.png)

---

## Three decisions

Hierarchy over manual tagging

Apex over flow - the walk needs assertions

A dedicated tier field, not an overloaded Priority

---

## Outrank

Repo: https://github.com/MalikaiAndLou/vip-triage

daniel.cadwell@proton.me
