-- Find last dose dates that come before the first dose
SELECT participant_id, first_dose_date, last_dose_date
FROM exposure
WHERE last_dose_date < first_dose_date;
