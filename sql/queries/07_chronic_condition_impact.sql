-- =====================================================================
-- Q7 — Chronic conditions: does having one change attendance?
-- =====================================================================

SELECT
    CASE
        WHEN hypertension AND diabetes THEN 'HTN + Diabetes'
        WHEN hypertension              THEN 'Hypertension only'
        WHEN diabetes                  THEN 'Diabetes only'
        WHEN alcoholism                THEN 'Alcoholism (any)'
        ELSE                                'No flagged condition'
    END                                                            AS cohort,
    COUNT(*)                                                       AS appointments,
    ROUND(AVG(age), 1)                                             AS mean_age,
    SUM(CASE WHEN no_show THEN 1 ELSE 0 END)                       AS no_shows,
    ROUND(100.0 * AVG(CASE WHEN no_show THEN 1 ELSE 0 END), 2)     AS no_show_rate_pct
FROM v_appointment_facts
GROUP BY cohort
ORDER BY no_show_rate_pct;

-- Pattern: chronic-condition cohorts tend to have LOWER no-show rates
-- (they have stronger reasons to attend). Alcoholism is the exception —
-- higher no-show, lifestyle confound.
