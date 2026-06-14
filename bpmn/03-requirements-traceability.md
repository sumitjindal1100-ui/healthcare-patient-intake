# Requirements Traceability

For every gap in [`02-gap-analysis.md`](02-gap-analysis.md), this table names
the requirement that fills it and the BPMN element in
[`to-be-bpmn.md`](to-be-bpmn.md) where that requirement is realised.

This is the document an auditor or PMO would read first.

---

| Gap ID | Requirement (numbered) | Type | BPMN element (To-Be) | Acceptance test |
|:--:|---|:--:|---|---|
| **G1** | **R1.1** — Patient may complete intake online before arrival; resume by QR at kiosk if interrupted | Functional | `D1` SMS + email with link → `D2` online intake | 95 % of bookings have a completed pre-reg payload at T-1 day |
| | R1.2 — Pre-reg form is WCAG 2.1 AA, Portuguese + English | Non-functional | `D2` | Lighthouse a11y ≥ 95 |
| **G2** | **R2.1** — Insurance status retrieved from SUS-Conecte at booking, < 2 s p95 | Functional | `D3` insurance API call | p95 latency ≤ 2 s in load test |
| | R2.2 — Exception queue handles API miss without blocking the patient | Functional | `G2 → D4` async clerk queue | 100 % of API failures route to queue; patient not blocked |
| **G3** | **R3.1** — No-show risk computed at booking; tiers Std / High | Functional | `S1` risk scorer + `G1` gateway | Model ROC-AUC ≥ 0.72 against held-out month |
| | R3.2 — High-risk bookings route to coordinator queue with personal outreach SLA ≤ 24 h | Functional | `G1 → S2` coordinator track | 100 % of high-risk outreach attempts logged inside 24 h |
| | R3.3 — Risk model retrained quarterly on the previous 12 months | Non-functional | (background job, not on flow) | Audit log shows quarterly retrain |
| **G4** | **R4.1** — Reminder cadence T-7, T-2, T-day | Functional | `R1` → `R2` → `R3` | All three sent for 100 % of eligible bookings |
| | R4.2 — Each reminder contains *Confirm* and *Reschedule* deep-links; tap releases slot ≤ 30 s | Functional | `R1`, `R2`, `R3` | End-to-end test: tap → slot reappears in pool within 30 s |
| **G5** | **R5.1** — Symptom-triage engine suggests Manchester priority + red-flag warnings | Functional | `N2` triage engine | Engine output present for 100 % of triage events; nurse override rate logged |
| | R5.2 — Nurse may override with single click; override reason captured | Functional | `N3` confirm/override | Override path is one click; reason captured for ≥ 95 % of overrides |
| **G6** | **R6.1** — EHR draft auto-populated from pre-reg payload | Functional | `A2` EHR draft load | Manual retype rate ≤ 5 % of fields |
| | R6.2 — End-of-shift typist role decommissioned | Operational | `A2` → `N1` → `H1` (no `EOS` step) | EOS step absent in To-Be SOP; FTE retired |
| **G7** | **R7.1** — Transport voucher offer attached to confirmation for top-5 underserved neighbourhoods | Functional | extends `R1` for flagged neighbourhoods | Voucher tap-through rate ≥ 25 % in pilot |
| **G8** | **R8.1** — Weekly no-show dashboard fed by `v_appointment_facts` | Operational | (out-of-flow) | Dashboard live; reviewed in ops huddle |
| | R8.2 — Reminder cadence A/B tested monthly | Operational | (out-of-flow) | A/B record book current |

---

## Counts at a glance

- **Gaps:** 8
- **Requirements:** 16 (functional 11 · non-functional 2 · operational 3)
- **Distinct BPMN elements touched:** 13
- **Acceptance tests defined:** 16 — all measurable, no "user delight" tests

---

## How to use this table during build-out

1. **Engineering** picks a gap, implements all its `Rx.y` rows, and ticks
   the acceptance tests.
2. **QA** runs the acceptance-test column as a checklist.
3. **PMO** uses the *Gap ID* column for status reporting — one row per gap
   on the burn-up chart.
4. **Audit** can trace any BPMN element back to a numbered requirement and
   from there to the data-driven gap that justified it.

Nothing in the To-Be diagram exists without a number in this table. That is
the working definition of "no scope creep" on this redesign.
