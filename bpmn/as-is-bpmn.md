# As-Is BPMN — Current Patient Intake

> Render with any Mermaid-aware viewer (GitHub, VS Code, the `index.html`
> dashboard).

```mermaid
%%{init: {'theme':'base','themeVariables': {'fontFamily':'Segoe UI','primaryColor':'#fff5f5','primaryBorderColor':'#c53030','lineColor':'#4a5568'}}}%%
flowchart TB
    classDef start    fill:#48bb78,stroke:#22543d,color:#fff,stroke-width:2px;
    classDef done     fill:#2d3748,stroke:#1a202c,color:#fff,stroke-width:2px;
    classDef manual   fill:#fed7d7,stroke:#c53030,color:#742a2a;
    classDef gateway  fill:#fefcbf,stroke:#b7791f,color:#744210;
    classDef pain     fill:#fc8181,stroke:#9b2c2c,color:#fff,stroke-width:3px;

    Start([Patient arrives at clinic]):::start
    Q1[Queue at reception]:::manual
    R1[Receptionist greets,<br/>hands paper intake form]:::manual
    P1[Patient fills 4-page<br/>paper form by hand]:::pain
    R2[Receptionist photocopies<br/>insurance + SUS cards]:::manual
    R3[Place card copies in<br/>back-office batch tray]:::pain
    IC[Insurance clerk works tray,<br/>calls insurer to verify]:::pain
    G1{Coverage<br/>verified?}:::gateway
    R4[Re-queue patient,<br/>verbal hand-off only]:::pain
    T1[Triage nurse calls patient,<br/>re-asks every question]:::pain
    T2[Vitals taken,<br/>written on paper]:::manual
    T3[Nurse assigns priority 1-5<br/>by judgement, no DSS]:::manual
    H1[Paper folder placed on<br/>clinician waiting bench]:::manual
    EOS[End-of-shift clerk types<br/>paper form into Klinika EHR]:::pain
    End([Encounter recorded]):::done

    Start --> Q1 --> R1 --> P1 --> R2 --> R3 --> IC --> G1
    G1 -- No --> R4 --> IC
    G1 -- Yes --> T1 --> T2 --> T3 --> H1 --> End
    H1 -. hours later .-> EOS -.-> End
```

---

## Reading the diagram

- **Coral cells** mark the seven manual / friction-heavy steps the redesign
  is targeting.
- **Bright red** outlines the four worst — the redesign's anchor points.
- The dotted edge at the bottom shows the **time gap** between the encounter
  and EHR entry: data is generated at noon, captured in the system at 6 PM.
  Anything happening between those times relies on paper.

---

## Cycle-time observation (90-min average)

| Step | Median min | 95th pct min |
|---|---:|---:|
| Wait to be seen at reception | 9 | 21 |
| Form fill (handwriting) | 11 | 24 |
| Insurance verification (incl. re-queue) | 23 | 58 |
| Triage queue + assessment | 19 | 38 |
| Hand-off / waiting bench | 14 | 32 |
| **End-to-end** | **76** | **173** |

Three-quarters of the 76-minute median is **waiting or duplicate work**.

---

## What's structurally broken

1. **Insurance verification is a batched, synchronous external call** that
   blocks the patient from progressing.
2. **The paper form is the source of truth for ~6 hours** — every
   downstream actor either re-asks the same questions or re-keys them.
3. **No risk signal travels with the booking.** A patient who has missed
   five prior appointments looks identical to a first-timer.
4. **The reminder process is open-loop.** A single SMS is sent and the
   system does not learn whether the patient saw it or intends to come.

These are the four anchors for the [To-Be design](to-be-bpmn.md).
