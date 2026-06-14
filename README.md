# Healthcare Patient Intake — SQL + BPMN (SA Track)

> **Live demo:** <https://sumitjindal1100-ui.github.io/healthcare-patient-intake/> · One of seven projects in my portfolio: <https://sumitjindal1100-ui.github.io/>

**A single repo combining a SQL analysis and a process redesign for one
healthcare problem: why one in five patients miss their primary-care
appointment, and what changes to the intake process would fix it.**

> **Executive summary —** Data shows a **20.2 % no-show rate** driven by
> long booking horizons, a single late SMS reminder, and an under-1 %
> "frequent-no-show" cohort invisible to the current process; the
> redesigned digital-front-door intake addresses every root cause for a
> projected drop to **13.5 %** and **≈ R$ 1.1 M / yr** of recoverable
> clinician time. Full version in
> [`docs/executive-summary.md`](docs/executive-summary.md).

---

## Open the dashboard

Open [`index.html`](index.html) in any modern browser — it's the
**Patient-Vitals dashboard**, a single-page interactive front end that
tells the same story the markdown files do, in pulse-monitor form.

---

## Repository map

```
healthcare-patient-intake/
├── README.md                            ← you are here
├── index.html                           ← interactive single-page dashboard
├── sql/                                 ← Part A — data analysis
│   ├── schema.sql                       ← Postgres schema + indexes + view
│   ├── queries/
│   │   ├── 01_no_show_rate_by_age.sql
│   │   ├── 02_no_show_by_neighbourhood.sql
│   │   ├── 03_no_show_by_day_of_week.sql
│   │   ├── 04_lead_time_correlation.sql
│   │   ├── 05_sms_effectiveness.sql
│   │   ├── 06_repeat_no_show_patients.sql
│   │   ├── 07_chronic_condition_impact.sql
│   │   ├── 08_scholarship_correlation.sql
│   │   ├── 09_age_gender_breakdown.sql
│   │   └── 10_monthly_trends.sql
│   └── findings.md                      ← the five findings that drove the redesign
├── bpmn/                                ← Part B — process redesign
│   ├── 01-process-narrative.md          ← actors, current steps, where it hurts
│   ├── as-is-bpmn.md                    ← Mermaid diagram + cycle-time table
│   ├── 02-gap-analysis.md               ← 8 ranked gaps with cost of inaction
│   ├── to-be-bpmn.md                    ← Mermaid diagram + projected impact
│   └── 03-requirements-traceability.md  ← gap → requirement → BPMN element
└── docs/
    └── executive-summary.md             ← the one-page version of the whole repo
```

---

## How the two halves connect

| SQL finding | BPMN response |
|---|---|
| 31 % no-show on 31+-day bookings | Multi-touch reminder cadence (`R1 → R2 → R3`) |
| SMS underperforms when sent once | Two-tap confirm/reschedule in every reminder |
| 0.9 % of patients = 16 % of misses | Risk score at booking → care-coordinator queue |
| Itararé / Santos Dumont > 26 % no-show | Transport voucher offer in confirmation |
| Welfare cohort 4 pp higher | Same voucher pathway, broader eligibility |

Every BPMN element is traceable back to a row in
[`sql/findings.md`](sql/findings.md) via
[`bpmn/03-requirements-traceability.md`](bpmn/03-requirements-traceability.md).

---

## Dataset

Medical Appointment No Shows — public, CC0. 110,527 records from a
Brazilian municipal clinic network, April–June 2016. The repo ships the
schema and queries; the raw CSV is left to the reader (Kaggle direct
download). Drop the CSV into a `data/` folder and the queries run as-is.

---

## How to reproduce the SQL run

```bash
# create db
createdb intake_demo

# schema + view + indexes
psql intake_demo -f sql/schema.sql

# load the kaggle csv (one-off)
psql intake_demo -c "\COPY appointments_raw FROM 'data/KaggleV2-May-2016.csv' CSV HEADER"

# run any of the 10 queries
psql intake_demo -f sql/queries/04_lead_time_correlation.sql
```

The queries are PostgreSQL 14+; SQLite/MySQL work with minor `GENERATED`
column tweaks called out in `schema.sql`.

---

## Track / grading note

This is the SA-track variant: **SQL Part A + BPMN Part B in one repo**,
tied together by the executive summary and the traceability table. The
dashboard (`index.html`) is the presentation layer over both.
