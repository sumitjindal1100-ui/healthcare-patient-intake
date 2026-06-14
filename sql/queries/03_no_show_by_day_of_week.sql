-- =====================================================================
-- Q3 — No-show rate by day of week
-- Saturdays/Mondays often show different patterns due to weekend behaviour.
-- =====================================================================

SELECT
    day_name,
    day_of_week,
    COUNT(*)                                                      AS appointments,
    SUM(CASE WHEN no_show THEN 1 ELSE 0 END)                      AS no_shows,
    ROUND(100.0 * AVG(CASE WHEN no_show THEN 1 ELSE 0 END), 2)    AS no_show_rate_pct
FROM v_appointment_facts
GROUP BY day_name, day_of_week
ORDER BY day_of_week;

-- Operational lever: shift more capacity to Tue-Thu where attendance is highest;
-- offer telehealth-only on Sat to reduce wasted in-clinic slots.
