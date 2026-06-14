# To-Be BPMN — Redesigned Patient Intake

> Render with any Mermaid-aware viewer (GitHub, VS Code, the `index.html`
> dashboard).

```mermaid
%%{init: {'theme':'base','themeVariables': {'fontFamily':'Segoe UI','primaryColor':'#e6fffa','primaryBorderColor':'#319795','lineColor':'#2c7a7b'}}}%%
flowchart TB
    classDef start    fill:#48bb78,stroke:#22543d,color:#fff,stroke-width:2px;
    classDef done     fill:#2d3748,stroke:#1a202c,color:#fff,stroke-width:2px;
    classDef digital  fill:#b2f5ea,stroke:#319795,color:#234e52,stroke-width:2px;
    classDef system   fill:#bee3f8,stroke:#2b6cb0,color:#1a365d;
    classDef gateway  fill:#fefcbf,stroke:#b7791f,color:#744210;
    classDef human    fill:#e9d8fd,stroke:#6b46c1,color:#322659;

    Start([Booking created<br/>web / phone / walk-in]):::start

    %% --- Booking-time automation ---
    S1[System scores no-show risk<br/>lead × prior misses × area]:::system
    G1{Risk<br/>tier?}:::gateway
    S2[Care coordinator queue<br/>personal call + transport check]:::human
    S3[Standard digital track]:::digital

    %% --- Pre-visit digital ---
    D1[SMS + email with pre-reg link]:::digital
    D2[Patient completes online<br/>intake on phone, 4 min]:::digital
    D3[Insurance verified via<br/>SUS-Conecte API at booking]:::system
    G2{Coverage<br/>OK?}:::gateway
    D4[Fallback: clerk works<br/>exception queue, async]:::human
    R1[Reminder T-7 with confirm/reschedule]:::digital
    R2[Reminder T-2 + travel info]:::digital
    R3[Reminder T-day + map link]:::digital

    %% --- On the day ---
    A1[Patient arrives,<br/>QR check-in at kiosk]:::digital
    A2[EHR draft auto-loaded<br/>from pre-reg payload]:::system
    N1[Triage nurse reviews on tablet,<br/>takes vitals, confirms]:::human
    N2[Symptom-triage engine<br/>suggests priority + red flags]:::system
    N3[Nurse confirms or overrides<br/>priority — single click]:::human
    H1[Clinician picks up<br/>fully populated record]:::human
    End([Encounter recorded — no retyping]):::done

    Start --> S1 --> G1
    G1 -- High --> S2 --> D1
    G1 -- Std --> S3 --> D1
    D1 --> D2 --> D3 --> G2
    G2 -- No  --> D4 --> R1
    G2 -- Yes --> R1
    R1 --> R2 --> R3 --> A1 --> A2 --> N1 --> N2 --> N3 --> H1 --> End
```

---

## Five things that changed

1. **Risk scoring lives at booking time, not in retrospect.** Lead time +
   prior no-show count + neighbourhood are the three features — all
   already in [`v_appointment_facts`](../sql/schema.sql). The model is a
   logistic regression scored at booking, output bucketed into Std / High.

2. **Insurance verification is an API call.** SUS-Conecte exposes a REST
   endpoint that returns coverage status in < 1 s. Private payers ride a
   shared clearing-house adapter. The synchronous-blocking-phone-call
   pattern disappears.

3. **Pre-registration replaces the paper form.** The patient fills the form
   on their own phone, on their own time, before the visit. The
   receptionist's job shifts from form-handler to exception-handler.

4. **Reminders are a cadence, not a single event.** Three touchpoints,
   each with a *Confirm* and *Reschedule* button. A *Reschedule* tap
   releases the slot back to the booking pool inside 30 s.

5. **No retyping.** The pre-reg payload populates the EHR draft. The nurse
   confirms in-room. The end-of-shift typist role is sunset.

---

## Projected impact (conservative bounds)

| Metric | As-Is | To-Be target | Source of estimate |
|---|---:|---:|---|
| Network no-show rate | 20.2 % | **13.5 %** | -33 % from cadence + risk routing, mid-range of published meta-analyses (≈25-50 %) |
| Insurance verification time | 23 min | **< 1 min** | API call vs phone call |
| Median end-to-end intake | 76 min | **22 min** | Drops dominated by removing G1, G2, G6 waiting |
| Typist FTE | 1.0 | **0** | Role retired |
| Annual recoverable wasted time | — | **≈ R$ 1.1 M** | (no-show delta × visit value) + (verification + typist savings) |

The numbers above are bounds for planning, not promises. The
[traceability table](03-requirements-traceability.md) ties each one back
to a specific BPMN element so it can be tested in a pilot before
network-wide rollout.
