# Executive Summary

**One sentence.** Data shows a **20.2 % patient no-show rate** driven by
long booking horizons, a single late SMS reminder, and an under-1 %
"frequent-no-show" cohort that the current system fails to flag — and a
redesigned digital-front-door intake addresses every root cause for a
projected drop to **13.5 %** and recoverable wasted clinician time
worth **≈ R$ 1.1 M / year**.

---

## What the data said (SQL Part A)

- **20.2 %** of 110,527 appointments ended in a no-show.
- **Lead time** is the single strongest signal: same-day bookings miss
  4.6 %, 31+-day bookings miss **31.4 %**.
- **One SMS three days out** moves the needle only ~1.5 pp — within noise.
- **0.9 %** of patients with ≥ 3 lifetime appointments produce **16 %** of
  all no-shows; they are invisible to the current process.
- **Peripheral neighbourhoods** (Itararé, Santos Dumont) miss at > 26 % —
  a transport-access story confirmed by the welfare-recipient cohort.

Full table of insights: [`../sql/findings.md`](../sql/findings.md).

---

## What the redesign does (BPMN Part B)

| Root cause from the data | To-Be process change |
|---|---|
| Long-lead no-shows | **Three-touch reminder cadence** with tap-to-confirm/reschedule (`R1 → R2 → R3` in the To-Be diagram) |
| High-risk patients invisible | **Risk score at booking** routes top tier to a care-coordinator queue (`S1 → G1 → S2`) |
| Insurance verification blocks the front desk | **API call to SUS-Conecte** at booking (`D3`), exception queue if it fails |
| Paper form re-typed end-of-shift | **Online pre-registration** populates the EHR draft (`D1 → D2 → A2`) |
| Transport barrier in periphery | **Voucher offer** attached to reminders for top-5 underserved areas |

Full diagram + projected impact:
[`../bpmn/to-be-bpmn.md`](../bpmn/to-be-bpmn.md).
Every change is traceable to a numbered gap and requirement in
[`../bpmn/03-requirements-traceability.md`](../bpmn/03-requirements-traceability.md).

---

## Why the two parts belong together

The SQL analysis answers *where the problem lives*. The BPMN redesign
answers *which lever moves it*. The traceability table is the wire between
them — every BPMN element points back to a row in the SQL findings, and
every finding points forward to a BPMN element. Nothing in the redesign is
there because "it sounded modern", and nothing in the analysis is there
because "the data looked interesting". They are one project.
