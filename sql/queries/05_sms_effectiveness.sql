-- =====================================================================
-- Q5 — SMS reminder effectiveness
-- Naive comparison + lead-time-controlled comparison.
-- Caveat: SMS is only sent for appointments with lead_time_days >= 3,
-- so a raw A/B comparison is biased. We control for lead time.
-- =====================================================================

-- 5a. Naive (biased)
SELECT
    sms_received,
    COUNT(*)                                                      AS appointments,
    ROUND(100.0 * AVG(CASE WHEN no_show THEN 1 ELSE 0 END), 2)    AS no_show_rate_pct
FROM v_appointment_facts
GROUP BY sms_received;

-- 5b. Like-for-like: only appointments where SMS could have been sent
WITH eligible AS (
    SELECT * FROM v_appointment_facts WHERE lead_time_days >= 3
)
SELECT
    sms_received,
    COUNT(*)                                                      AS appointments,
    ROUND(100.0 * AVG(CASE WHEN no_show THEN 1 ELSE 0 END), 2)    AS no_show_rate_pct
FROM eligible
GROUP BY sms_received;

-- Counter-intuitive finding: in the raw data, SMS recipients actually have
-- a HIGHER no-show rate (because SMS is only sent to long-lead bookings).
-- After controlling for lead time the gap shrinks but does NOT reverse —
-- a single SMS three days out is not enough. The To-Be process therefore
-- proposes a multi-touch reminder cadence (T-7, T-2, T-day) plus
-- two-tap confirm/reschedule.
