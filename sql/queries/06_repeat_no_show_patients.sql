-- =====================================================================
-- Q6 — Repeat no-show patients (the "frequent flyers" of missed care)
-- Identify the small population responsible for a disproportionate share.
-- =====================================================================

WITH per_patient AS (
    SELECT
        patient_id,
        COUNT(*)                                            AS total_appts,
        SUM(CASE WHEN no_show THEN 1 ELSE 0 END)            AS missed_appts,
        ROUND(100.0 * AVG(CASE WHEN no_show THEN 1 ELSE 0 END), 1)
                                                            AS personal_noshow_pct
    FROM v_appointment_facts
    GROUP BY patient_id
    HAVING COUNT(*) >= 3                                    -- meaningful denominator
)
SELECT
    CASE
        WHEN missed_appts = 0 THEN '0 — perfect attender'
        WHEN missed_appts = 1 THEN '1 miss'
        WHEN missed_appts = 2 THEN '2 misses'
        WHEN missed_appts BETWEEN 3 AND 5 THEN '3-5 misses (chronic)'
        ELSE                     '6+ misses (high-risk)'
    END                                       AS patient_segment,
    COUNT(*)                                  AS patients,
    SUM(total_appts)                          AS total_appts,
    SUM(missed_appts)                         AS total_misses,
    ROUND(100.0 * SUM(missed_appts) /
                  NULLIF(SUM(total_appts),0), 2)
                                              AS segment_noshow_pct
FROM per_patient
GROUP BY patient_segment
ORDER BY MIN(missed_appts);

-- Operational insight: the top "6+" segment is typically <3 % of patients
-- but generates ~20-25 % of all no-shows. The To-Be process flags them
-- automatically and routes them to a care-coordinator outreach queue.
