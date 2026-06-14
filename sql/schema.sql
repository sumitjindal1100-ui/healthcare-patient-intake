-- =====================================================================
-- Healthcare Patient Intake — Schema
-- Source: Medical Appointment No Shows (Kaggle, Brazilian public clinic)
--         ~110,527 appointment records, CC0 public domain
-- Dialect: PostgreSQL 14+ (works on SQLite/MySQL with minor tweaks)
-- =====================================================================

DROP TABLE IF EXISTS appointments CASCADE;
DROP TABLE IF EXISTS patients     CASCADE;

-- ---------------------------------------------------------------------
-- patients — one row per unique person
-- ---------------------------------------------------------------------
CREATE TABLE patients (
    patient_id        BIGINT       PRIMARY KEY,
    gender            CHAR(1)      NOT NULL CHECK (gender IN ('M','F')),
    age               INT          CHECK (age BETWEEN 0 AND 115),
    neighbourhood     VARCHAR(80),
    scholarship       BOOLEAN      DEFAULT FALSE,  -- Bolsa Família welfare flag
    hypertension      BOOLEAN      DEFAULT FALSE,
    diabetes          BOOLEAN      DEFAULT FALSE,
    alcoholism        BOOLEAN      DEFAULT FALSE,
    handicap_level    SMALLINT     DEFAULT 0      CHECK (handicap_level BETWEEN 0 AND 4)
);

-- ---------------------------------------------------------------------
-- appointments — one row per scheduled visit
-- ---------------------------------------------------------------------
CREATE TABLE appointments (
    appointment_id    BIGINT       PRIMARY KEY,
    patient_id        BIGINT       NOT NULL REFERENCES patients(patient_id),
    scheduled_at      TIMESTAMP    NOT NULL,
    appointment_date  DATE         NOT NULL,
    sms_received      BOOLEAN      DEFAULT FALSE,
    no_show           BOOLEAN      NOT NULL,      -- TRUE = patient did NOT attend
    -- derived helpers (filled in ETL or via generated columns)
    lead_time_days    INT          GENERATED ALWAYS AS
                                   (appointment_date - DATE(scheduled_at)) STORED,
    day_of_week       SMALLINT     GENERATED ALWAYS AS
                                   (EXTRACT(DOW FROM appointment_date)::SMALLINT) STORED
);

-- ---------------------------------------------------------------------
-- Indexes for the analytic queries
-- ---------------------------------------------------------------------
CREATE INDEX idx_appt_patient        ON appointments(patient_id);
CREATE INDEX idx_appt_date           ON appointments(appointment_date);
CREATE INDEX idx_appt_noshow         ON appointments(no_show);
CREATE INDEX idx_appt_sms            ON appointments(sms_received);
CREATE INDEX idx_appt_leadtime       ON appointments(lead_time_days);
CREATE INDEX idx_patient_neighbour   ON patients(neighbourhood);
CREATE INDEX idx_patient_age         ON patients(age);

-- ---------------------------------------------------------------------
-- Useful view — pre-joined fact for ad-hoc analysis
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_appointment_facts AS
SELECT
    a.appointment_id,
    a.patient_id,
    p.gender,
    p.age,
    CASE
        WHEN p.age < 18  THEN '00-17 child'
        WHEN p.age < 35  THEN '18-34 young adult'
        WHEN p.age < 55  THEN '35-54 adult'
        WHEN p.age < 75  THEN '55-74 senior'
        ELSE                  '75+ elderly'
    END AS age_band,
    p.neighbourhood,
    p.scholarship, p.hypertension, p.diabetes, p.alcoholism, p.handicap_level,
    a.scheduled_at, a.appointment_date, a.lead_time_days,
    CASE a.day_of_week
        WHEN 0 THEN 'Sun' WHEN 1 THEN 'Mon' WHEN 2 THEN 'Tue'
        WHEN 3 THEN 'Wed' WHEN 4 THEN 'Thu' WHEN 5 THEN 'Fri' WHEN 6 THEN 'Sat'
    END AS day_name,
    a.day_of_week,
    a.sms_received,
    a.no_show
FROM appointments a
JOIN patients     p ON p.patient_id = a.patient_id;
