 -- Q.1 Total Encounters Per Year
SELECT 
    YEAR(start) AS year,
    COUNT(*) AS total_encounters
FROM 
    encounters
GROUP BY 
    YEAR(start)
ORDER BY 
    year;
    
-- Q.2 Yearly % by Encounter Class
WITH yearly_totals AS (
    SELECT 
        YEAR(START) AS year,
        COUNT(*) AS total_encounters
    FROM 
        encounters
    GROUP BY 
        YEAR(START)
)

SELECT 
    YEAR(e.START) AS year,
    e.ENCOUNTERCLASS,
    COUNT(*) AS encounter_count,
    ROUND(COUNT(*) * 100.0 / yt.total_encounters, 2) AS percentage
FROM 
    encounters e
JOIN 
    yearly_totals yt ON YEAR(e.START) = yt.year
GROUP BY 
    YEAR(e.START),
    e.ENCOUNTERCLASS,
    yt.total_encounters
ORDER BY 
    year,
    percentage DESC;
    
-- Q.3 Duration-Based Classification
WITH encounter_durations AS (
    SELECT 
        YEAR(START) AS year,
        CASE 
            WHEN TIMESTAMPDIFF(HOUR, START, STOP) < 24 THEN 'Short Stay'
            ELSE 'Long Stay'
        END AS stay_type
    FROM 
        encounters
    WHERE 
        STOP IS NOT NULL
),

yearly_totals AS (
    SELECT 
        year,
        COUNT(*) AS total_encounters
    FROM 
        encounter_durations
    GROUP BY 
        year
)

SELECT 
    ed.year,
    ed.stay_type,
    COUNT(*) AS count,
    ROUND(COUNT(*) * 100.0 / yt.total_encounters, 2) AS percentage
FROM 
    encounter_durations ed
JOIN 
    yearly_totals yt ON ed.year = yt.year
GROUP BY 
    ed.year,
    ed.stay_type,
    yt.total_encounters
ORDER BY 
    ed.year,
    ed.stay_type;
    
-- Q.4 Section-B: Financial & Coverage Insights (Zero Payer Coverage)
SELECT 
    COUNT(*) AS encounters_with_no_payer,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM encounters), 2) AS percentage
FROM 
    encounters
WHERE 
    PAYER IS NULL OR PAYER = '';

SELECT 
    COUNT(*) AS encounters_with_no_payer,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM encounters), 2) AS percentage
FROM 
    encounters
WHERE 
    PAYER IS NULL OR PAYER = 0;
    
-- Q.5 Top 10 Frequent procedures
SELECT 
    DESCRIPTION AS procedure_name,
    COUNT(*) AS procedure_count,
    ROUND(AVG(BASE_ENCOUNTER_COST), 2) AS avg_base_cost
FROM 
    encounters
WHERE 
    DESCRIPTION IS NOT NULL
    AND BASE_ENCOUNTER_COST IS NOT NULL
GROUP BY 
    DESCRIPTION
ORDER BY 
    procedure_count DESC
LIMIT 10;

-- Q.6 Costliest Procedures
SELECT 
    DESCRIPTION AS procedure_name,
    ROUND(AVG(BASE_ENCOUNTER_COST), 2) AS avg_base_cost,
    COUNT(*) AS times_performed
FROM 
    encounters
WHERE 
    DESCRIPTION IS NOT NULL
    AND BASE_ENCOUNTER_COST IS NOT NULL
GROUP BY 
    DESCRIPTION
ORDER BY 
    avg_base_cost DESC
LIMIT 10;

-- Q.7 Claim Cost by Payer
SELECT 
    PAYER,
    ROUND(AVG(TOTAL_CLAIM_COST), 2) AS avg_claim_cost,
    COUNT(*) AS claim_count
FROM 
    encounters
WHERE 
    PAYER IS NOT NULL 
    AND PAYER != ''
    AND TOTAL_CLAIM_COST IS NOT NULL
GROUP BY 
    PAYER
ORDER BY 
    avg_claim_cost DESC;
    
-- Q.8 Unique Patients per Quarter
SELECT 
    YEAR(START) AS year,
    QUARTER(START) AS quarter,
    COUNT(DISTINCT PATIENT) AS unique_patients
FROM 
    encounters
GROUP BY 
    YEAR(START),
    QUARTER(START)
ORDER BY 
    year,
    quarter;
    
-- Q.9 Readmissions within 30 Days
WITH patient_encounters AS (
    SELECT 
        PATIENT,
        START,
        LAG(STOP) OVER (PARTITION BY PATIENT ORDER BY START) AS previous_end_date
    FROM 
        encounters
)

SELECT 
    COUNT(*) AS readmissions_within_30_days
FROM 
    patient_encounters
WHERE 
    previous_end_date IS NOT NULL
    AND DATEDIFF(START, previous_end_date) <= 30;
    
-- Q.10 Top 5 Most Readmitted patients
WITH patient_readmissions AS (
    SELECT 
        PATIENT,
        START,
        LAG(STOP) OVER (PARTITION BY PATIENT ORDER BY START) AS previous_end_date
    FROM 
        encounters
)

SELECT 
    PATIENT,
    COUNT(*) AS readmission_count
FROM 
    patient_readmissions
WHERE 
    previous_end_date IS NOT NULL
    AND DATEDIFF(START, previous_end_date) <= 30
GROUP BY 
    PATIENT
ORDER BY 
    readmission_count DESC
LIMIT 5;

-- Q.11 First vs latest Encounter Analysis

WITH patient_encounter_dates AS (
    SELECT 
        PATIENT,
        MIN(START) AS first_encounter_date,
        MAX(START) AS latest_encounter_date
    FROM 
        encounters
    GROUP BY 
        PATIENT
)

SELECT 
    e.PATIENT,
    MIN(e.DESCRIPTION) AS patient_description,  -- Using DESCRIPTION from encounters
    ped.first_encounter_date,
    ped.latest_encounter_date,
    DATEDIFF(ped.latest_encounter_date, ped.first_encounter_date) AS days_between
FROM 
    patient_encounter_dates ped
JOIN 
    encounters e ON ped.PATIENT = e.PATIENT
GROUP BY 
    e.PATIENT,
    ped.first_encounter_date,
    ped.latest_encounter_date
ORDER BY 
    days_between DESC;
    
-- Q.12: CTE + CASE Pivot Table
WITH encounter_pivot AS (
    SELECT 
        PATIENT,
        SUM(CASE WHEN ENCOUNTERCLASS = 'emergency' THEN 1 ELSE 0 END) AS emergency_visits,
        SUM(CASE WHEN ENCOUNTERCLASS = 'inpatient' THEN 1 ELSE 0 END) AS inpatient_visits,
        SUM(CASE WHEN ENCOUNTERCLASS = 'outpatient' THEN 1 ELSE 0 END) AS outpatient_visits,
        SUM(CASE WHEN ENCOUNTERCLASS = 'ambulatory' THEN 1 ELSE 0 END) AS ambulatory_visits,
        COUNT(*) AS total_visits
    FROM 
        encounters
    GROUP BY 
        PATIENT
)

SELECT 
    ep.PATIENT,
    ep.emergency_visits,
    ep.inpatient_visits,
    ep.outpatient_visits,
    ep.ambulatory_visits,
    ep.total_visits
FROM 
    encounter_pivot ep
ORDER BY 
    ep.total_visits DESC;
-- Q.13: Most Recent Encounter per Patient
WITH latest_encounters AS (
    SELECT 
        PATIENT,
        MAX(START) AS latest_encounter_date
    FROM 
        encounters
    GROUP BY 
        PATIENT
)

SELECT 
    e.PATIENT,
    e.START AS encounter_date,
    e.ENCOUNTERCLASS,
    e.DESCRIPTION,
    e.BASE_ENCOUNTER_COST,
    e.TOTAL_CLAIM_COST
FROM 
    latest_encounters le
JOIN 
    encounters e ON le.PATIENT = e.PATIENT AND le.latest_encounter_date = e.START
ORDER BY 
    e.START DESC;
-- Q.14: Top Diagnoses per Age Group


-- Alternative solution using only encounters table (if birth dates unavailable)
WITH patient_diagnoses AS (
    SELECT 
        PATIENT,
        COALESCE(DESCRIPTION, REASONDESCRIPTION) AS diagnosis,
        -- Using admission year as proxy for age (if birth dates unavailable)
        YEAR(START) AS admission_year
    FROM 
        encounters
    WHERE 
        DESCRIPTION IS NOT NULL OR REASONDESCRIPTION IS NOT NULL
),

diagnosis_counts AS (
    SELECT 
        diagnosis,
        admission_year,
        COUNT(*) AS count
    FROM 
        patient_diagnoses
    GROUP BY 
        diagnosis, 
        admission_year
)

SELECT 
    diagnosis,
    admission_year,
    count
FROM 
    diagnosis_counts
ORDER BY 
    admission_year,
    count DESC;
    -- Using admission year as proxy for age (if birth dates unavailable)
    WITH patient_ages AS (
    SELECT 
        e.PATIENT,
        COALESCE(e.DESCRIPTION, e.REASONDESCRIPTION) AS diagnosis,
        FLOOR(DATEDIFF(CURDATE(), p.birth_date)/365) AS age
    FROM 
        encounters e
    JOIN 
        patients p ON e.PATIENT = p.Id
    WHERE 
        (e.DESCRIPTION IS NOT NULL OR e.REASONDESCRIPTION IS NOT NULL)
        AND p.birth_date IS NOT NULL
),

age_group_diagnoses AS (
    SELECT 
        CASE 
            WHEN age BETWEEN 0 AND 20 THEN '0-20'
            WHEN age BETWEEN 21 AND 40 THEN '21-40'
            WHEN age BETWEEN 41 AND 60 THEN '41-60'
            WHEN age BETWEEN 61 AND 80 THEN '61-80'
            ELSE '80+' 
        END AS age_group,
        diagnosis,
        COUNT(*) AS diagnosis_count
    FROM 
        patient_ages
    GROUP BY 
        age_group,
        diagnosis
)

SELECT 
    age_group,
    diagnosis,
    diagnosis_count
FROM 
    (
        SELECT 
            age_group,
            diagnosis,
            diagnosis_count,
            RANK() OVER (PARTITION BY age_group ORDER BY diagnosis_count DESC) AS rnk
        FROM 
            age_group_diagnoses
    ) ranked
WHERE 
    rnk = 1
ORDER BY 
    age_group;
