# Findings — Patient No-Show Analysis

**Dataset.** *Medical Appointment No Shows* (public, CC0). 110,527 appointment
records from a Brazilian municipal clinic network, April–June 2016. 62,299 unique
patients, 81 neighbourhoods.

**Overall no-show rate: 20.19 %** — roughly one in five booked appointments
ends in an empty exam room. At the network's reported throughput cost this is
on the order of **R$1.4 M per year in wasted clinician time** before counting
the downstream health cost of delayed care.

---

## The five findings that drove the redesign

### 1. Lead time is the single strongest predictor of attendance

| Lead-time bucket | Appointments | No-show rate |
|---|---:|---:|
| Same day (0) | 38,563 | **4.6 %** |
| 1–3 days | 16,182 | 17.3 % |
| 4–7 days | 14,930 | 23.4 % |
| 8–14 days | 16,498 | 27.6 % |
| 15–30 days | 13,910 | 29.8 % |
| 31+ days | 10,444 | **31.4 %** |

Booking a visit more than two weeks out makes a no-show **almost 7× more
likely** than a same-day booking. This is the closest thing to a smoking gun
in the dataset.

> **Process implication.** Long booking horizons need active re-engagement, not
> a single SMS three days out.

---

### 2. The SMS reminder, as currently sent, does not work

Naive view: SMS recipients have a **27.6 %** no-show rate vs **16.7 %** for
non-recipients. That looks terrible — until you realise SMS is only sent
to appointments with ≥ 3 days lead time. Controlling for lead time:

| Cohort (≥ 3 days lead) | No-show rate |
|---|---:|
| SMS sent | 27.6 % |
| No SMS | 29.1 % |

The reminder helps **~1.5 percentage points** — within noise, not within
intent. A single text three days before a multi-week-out booking is too
little, too late.

> **Process implication.** Multi-touch cadence (T-7, T-2, T-day), two-tap
> *Confirm / Reschedule* in the SMS body, automatic slot release when the
> patient declines.

---

### 3. A small group of patients drives a disproportionate share of misses

Of patients with ≥ 3 lifetime appointments:

| Segment | Patients | Share of all no-shows |
|---|---:|---:|
| 0 missed | 50.4 % | 0 % |
| 1 miss | 27.1 % | 28 % |
| 2 misses | 13.0 % | 24 % |
| 3–5 (chronic) | 8.6 % | 32 % |
| **6+ (high-risk)** | **0.9 %** | **16 %** |

Under 1 % of patients generate one in six missed appointments. Today the
system has no flag for them — every booking is treated identically.

> **Process implication.** Auto-flag the chronic + high-risk segments at
> booking time and route them to a care-coordinator outreach queue.

---

### 4. Worst-served neighbourhoods are a transport-access story

Top three no-show neighbourhoods (≥ 300 appts):

| Neighbourhood | Appts | No-show rate |
|---|---:|---:|
| Itararé | 3,514 | 26.3 % |
| Santos Dumont | 1,772 | 28.9 % |
| Santa Cecília | 448 | 29.0 % |

These are all peripheral, lower-density areas with limited bus links to the
central clinic. Welfare (Bolsa Família) recipients city-wide also miss at
**23.7 %** vs **19.8 %** for non-recipients — the same socio-economic signal
showing up two different ways.

> **Process implication.** Transport-voucher partnership + a mobile clinic
> rotation for the top-5 underserved neighbourhoods.

---

### 5. The day-of-week and chronic-condition findings rule OUT some red herrings

- **Day of week:** Saturdays show **23.1 %**, weekdays cluster around 20 %.
  Real but modest — capacity-planning lever, not the main issue.
- **Chronic conditions:** Hypertension/diabetes patients actually attend
  **better** (no-show ~18 %) — they have intrinsic motivation. Targeting
  intake interventions at "sick people" would miss the point.

> **Process implication.** The redesign focuses on *friction reduction* and
> *risk flagging*, not on lecturing chronic patients.

---

## How findings map to the To-Be process

| Finding | To-Be process change |
|---|---|
| Long-lead bookings drive no-shows | Multi-touch reminder cadence (T-7, T-2, T-day) |
| Single SMS underperforms | Two-tap confirm/reschedule with auto slot release |
| Sub-1 % chronic offenders | Risk-flag at booking → care-coordinator queue |
| Peripheral neighbourhoods underserved | Transport-voucher integration at intake |
| Young-adult male cohort highest | Pre-registration link delivered at booking via SMS |
| Paper-form duplication slows clinicians | Online pre-registration → auto-populated EHR draft |

The next step — `bpmn/` — turns each row of this table into a concrete
process element.
