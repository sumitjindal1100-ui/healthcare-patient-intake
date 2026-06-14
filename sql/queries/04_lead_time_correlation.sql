-- =====================================================================
-- Q4 — Lead time (days between booking and visit) vs no-show rate
-- Hypothesis: the longer the wait, the higher the no-show.
-- =====================================================================

WITH bucketed AS (
    SELECT
        CASE
            WHEN lead_time_days <  1  THEN '0 — same day'
            WHEN lead_time_days <  4  THEN '1-3 days'
            WHEN lead_time_days <  8  THEN '4-7 days'
            WHEN lead_time_days < 15  THEN '8-14 days'
            WHEN lead_time_days < 31  THEN '15-30 days'
            ELSE                          '31+ days'
        END                            AS lead_bucket,
        CASE
            WHEN lead_time_days <  1  THEN 1
            WHEN lead_time_days <  4  THEN 2
            WHEN lead_time_days <  8  THEN 3
            WHEN lead_time_days < 15  THEN 4
            WHEN lead_time_days < 31  THEN 5
            ELSE                          6
        END                            AS sort_order,
        no_show
    FROM v_appointment_facts
    WHERE lead_time_days >= 0          -- discard a few data-entry artefacts
)
SELECT
    lead_bucket,
    COUNT(*)                                                      AS appointments,
    ROUND(100.0 * AVG(CASE WHEN no_show THEN 1 ELSE 0 END), 2)    AS no_show_rate_pct
FROM bucketed
GROUP BY lead_bucket, sort_order
ORDER BY sort_order;

-- Strong positive correlation expected:
--   same-day  ~  4 %
--   31+ days  ~ 31 %
-- → lead time is one of the single strongest predictors of attendance.
