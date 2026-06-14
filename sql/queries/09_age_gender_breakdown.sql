-- =====================================================================
-- Q9 — Age × gender heatmap
-- Two-dimensional view for the dashboard heatmap.
-- =====================================================================

SELECT
    age_band,
    gender,
    COUNT(*)                                                       AS appointments,
    ROUND(100.0 * AVG(CASE WHEN no_show THEN 1 ELSE 0 END), 2)     AS no_show_rate_pct
FROM v_appointment_facts
GROUP BY age_band, gender
ORDER BY age_band, gender;

-- Useful for: detecting that young-adult men (18-34, M) carry the highest
-- combined no-show rate — actionable cohort for SMS-with-confirm push.
