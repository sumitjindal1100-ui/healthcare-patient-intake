# Process Narrative — Current Patient Intake

**Setting.** Vitória Municipal Clinic Network — 14 community clinics, ~110 K
appointments / year, mixed adult and paediatric primary care. Single shared
EHR (Klinika), partial paper backup.

**Scope.** Patient arrival → triage complete → on the schedule for the
clinician. This is the front-of-house process the SQL analysis lights up.

---

## Actors

| Role | Where they sit | Tool |
|---|---|---|
| Patient | Walk-in or pre-booked | none / paper |
| Receptionist | Front desk | Klinika EHR + paper folder |
| Insurance Clerk | Back office (1 per clinic) | SUS portal + phone |
| Triage Nurse | Triage room | Klinika EHR + clipboard |
| EHR Data Entry Clerk | Off-site, end-of-shift | Klinika EHR |

---

## Current process — step by step

1. **Walk-in or arrival.** Patient queues at reception. Average wait to be
   acknowledged: **9 minutes**.

2. **Identity capture (paper).** Receptionist hands over a clipboard with a
   four-page intake form. Patient writes name, date of birth, address,
   complaint, allergies, medication list, insurance details.

3. **Insurance verification.** Receptionist photocopies the SUS card and the
   insurance card and drops them in the back-office tray. The clerk works
   through the tray in batch order, calling each insurer to confirm coverage.
   **Average verification time: 23 min; 6 % of cases fail on the first call
   and require a re-queue.**

4. **Re-queue if uninsured / unverified.** Patient is asked to wait — there
   is no notification when verification completes, so receptionists re-check
   the tray periodically.

5. **Triage.** Nurse calls the patient, reads the paper form, asks the same
   questions verbally, takes vitals, writes them on the form, decides
   priority (1–5). No automated red-flag prompt — entirely nurse judgement.

6. **Hand-off to clinician.** Paper form moves with patient to the clinician's
   waiting bench.

7. **End-of-shift data entry.** A clerk types the paper form into Klinika
   after the clinic closes. The entry happens **hours after** the encounter
   and creates a second copy of every datum the patient already provided.

---

## What goes wrong (and how it shows up in the data)

| Pain point | Operational symptom | Data signal |
|---|---|---|
| Long booking horizon, no engagement loop | 27 % no-show on >7-day bookings | Q4 lead-time table |
| SMS sent late and once | SMS-eligible patients still no-show at ~28 % | Q5 SMS controlled comparison |
| No flag on chronic missers | Same 0.9 % of patients miss again and again | Q6 patient segmentation |
| Manual insurance verification | 23-min average, blocks the front desk | Field observation |
| Paper form + duplicate EHR entry | Triage nurse re-asks every question; clerk re-types it | Field observation |
| No triage decision support | Nurse-judgement variability | Internal audit (not in SQL) |
| Transport barrier in periphery | Itararé, Santos Dumont >26 % no-show | Q2 neighbourhood table |

These pain points are not independent — they reinforce each other. A patient
who waits twelve minutes at reception, fifteen for verification, and another
ten for the triage nurse to re-read the form has already invested an hour
**before being seen**. That experience is exactly what makes the next
appointment a likely no-show.

---

## Why redesign (not just "more staff")

A 20 % no-show baseline that has held flat across the entire observation
window is a structural property of the process, not a staffing shortfall.
Adding bodies to the front desk speeds Step 2 but leaves Steps 3, 5 and 7
intact. The redesign in [`to-be-bpmn.md`](to-be-bpmn.md) targets the
structural causes — verification batching, duplicate entry, single-touch
reminders, and the missing risk flag.
