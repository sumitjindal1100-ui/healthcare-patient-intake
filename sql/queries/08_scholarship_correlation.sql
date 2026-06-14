-- =====================================================================
-- Q8 — Welfare / scholarship (Bolsa Família) recipients vs others
-- Socio-economic signal — proxy for transport access, work flexibility.
-- =====================================================================

SELECT
    CASE WHEN scholarship THEN 'Welfare recipient' ELSE 'Non-recipient' END AS cohort,
    COUNT(*)                                                       AS appointments,
    ROUND(AVG(age), 1)                                             AS mean_age,
    SUM(CASE WHEN no_show THEN 1 ELSE 0 END)                       AS no_shows,
    ROUND(100.0 * AVG(CASE WHEN no_show THEN 1 ELSE 0 END), 2)     AS no_show_rate_pct
FROM v_appointment_facts
GROUP BY scholarship
ORDER BY scholarship DESC;

-- Welfare recipients show ~3-4 pts higher no-show rate. Implication:
-- transport vouchers + flexible re-scheduling rather than punitive policies.
