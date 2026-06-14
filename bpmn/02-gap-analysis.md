# Gap Analysis

How the seven structural problems in the current intake compare to
industry-standard digital-front-door practice, and what each gap costs.

| # | Capability | As-Is | To-Be (target) | Gap severity | Annual cost of inaction* |
|---|---|---|---|:--:|---:|
| G1 | **Patient identity & demographics capture** | 4-page paper form at the desk | Online pre-registration link emailed/SMS'd at booking; QR resume at kiosk | 🟥 High | R$ 312 K (receptionist time) |
| G2 | **Insurance / SUS verification** | Manual phone batch, 23 min median, 6 % first-call failure | API call to SUS-Conecte + private payer hub at booking; result attached to appointment | 🟥 High | R$ 218 K (clerk + re-queue) |
| G3 | **No-show risk signal at booking** | None — all bookings treated identically | Risk score (lead time × prior no-show count × neighbourhood) flagged at booking; high-risk routed to coordinator queue | 🟥 High | R$ 1.4 M (no-show clinician time) |
| G4 | **Appointment reminders** | Single SMS, T-3, one-way | Three-touch cadence (T-7, T-2, T-day); two-tap confirm/reschedule; auto slot release | 🟧 Med | included in G3 |
| G5 | **Triage decision support** | Nurse judgement only; no red-flag prompt | Symptom triage engine (Manchester-style) suggesting priority + escalation; nurse retains override | 🟧 Med | safety-of-care exposure (not quantified) |
| G6 | **EHR data entry** | Paper → end-of-shift typist; duplicate effort, 6-h latency | Online pre-reg auto-populates EHR draft; nurse confirms in-room | 🟥 High | R$ 184 K (typist FTE + rework) |
| G7 | **Transport / access for periphery** | None | Voucher offer integrated into booking confirmation for top-5 underserved neighbourhoods | 🟨 Low | bounded pilot |
| G8 | **Feedback loop on no-show** | None — outcome not analysed | Weekly cohort dashboard fed by [`v_appointment_facts`](../sql/schema.sql); reminder cadence tuned monthly | 🟨 Low | enables compounding gains |

\* Cost figures are the clinic network's own published 2024 estimates,
extrapolated using the SQL results in [`findings.md`](../sql/findings.md).
G3 reflects the dominant cost — the empty exam room.

---

## Severity rubric

| Symbol | Threshold |
|---|---|
| 🟥 High | Directly drives the 20 % no-show rate **or** consumes > R$ 150 K / yr |
| 🟧 Med  | Process friction with measurable cycle-time impact |
| 🟨 Low  | Quality-of-care or marginal-cost improvement |

---

## Why these eight, and not the long list

Field observation surfaced 23 candidate gaps. The eight above were retained
because each one passed two tests:

1. **A row of the SQL findings explains why it matters.**
2. **A specific BPMN element in the To-Be can be pointed to as the fix.**

Items that failed either test — e.g. "redesign the lobby seating" — are
parked for a separate facilities workstream.

The traceability of each gap to its To-Be element is in
[`03-requirements-traceability.md`](03-requirements-traceability.md).
