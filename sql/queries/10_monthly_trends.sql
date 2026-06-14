-- =====================================================================
-- Q10 — Monthly trend + 7-day moving average baseline
-- Did the rate drift over the observation window?
-- =====================================================================

WITH daily AS (
    SELECT
        appointment_date,
        COUNT(*)                                                AS appts,
        AVG(CASE WHEN no_show THEN 1.0 ELSE 0.0 END)            AS noshow_rate
    FROM v_appointment_facts
    GROUP BY appointment_date
)
SELECT
    appointment_date,
    appts,
    ROUND(100.0 * noshow_rate, 2)                               AS daily_pct,
    ROUND(100.0 * AVG(noshow_rate) OVER (
        ORDER BY appointment_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2)                                                       AS rolling_7d_pct
FROM daily
ORDER BY appointment_date;

-- Trend interpretation: a stable baseline says no-shows are a STRUCTURAL
-- problem (process design), not a one-off shock — supports the redesign case.
