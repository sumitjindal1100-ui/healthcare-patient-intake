-- =====================================================================
-- Q2 — Worst-performing neighbourhoods (Top 10 by no-show rate)
-- Filtered to neighbourhoods with >= 300 appointments to avoid small-N noise.
-- =====================================================================

SELECT
    neighbourhood,
    COUNT(*)                                                      AS appointments,
    SUM(CASE WHEN no_show THEN 1 ELSE 0 END)                      AS no_shows,
    ROUND(100.0 * AVG(CASE WHEN no_show THEN 1 ELSE 0 END), 2)    AS no_show_rate_pct
FROM v_appointment_facts
GROUP BY neighbourhood
HAVING COUNT(*) >= 300
ORDER BY no_show_rate_pct DESC
LIMIT 10;

-- Use case: outreach team can target community-health interventions
-- (transport vouchers, mobile clinics) in the top-5 ZIP-equivalent areas.
