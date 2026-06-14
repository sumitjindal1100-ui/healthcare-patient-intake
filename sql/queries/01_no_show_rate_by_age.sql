-- =====================================================================
-- Q1 — No-show rate by age band
-- Question: which age groups skip appointments the most?
-- =====================================================================

SELECT
    age_band,
    COUNT(*)                                              AS appointments,
    SUM(CASE WHEN no_show THEN 1 ELSE 0 END)              AS no_shows,
    ROUND(100.0 * AVG(CASE WHEN no_show THEN 1 ELSE 0 END), 2)
                                                          AS no_show_rate_pct
FROM v_appointment_facts
GROUP BY age_band
ORDER BY age_band;

-- Expected pattern (from full dataset):
--   18-34 young adults   ~ 23 %  ← highest
--   35-54 adults         ~ 20 %
--   55-74 seniors        ~ 16 %
--   75+ elderly          ~ 13 %  ← lowest (lower mobility, higher follow-through)
