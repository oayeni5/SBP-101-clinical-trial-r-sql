-- Remove exact copies of raw readings
WITH bp_working AS (
  SELECT DISTINCT *
    FROM raw_bp
),
-- Keep Week 12 and eligible Day 1 readings
eligible_readings AS (
  SELECT b.participant_id, b.visit, b.systolic_bp
  FROM bp_working AS b
  LEFT JOIN exposure AS e
  ON b.participant_id = e.participant_id
  WHERE b.visit = 'Week 12'
  OR (
    b.visit = 'Day 1'
    AND (
      e.participant_id IS NULL
      OR (b.measurement_date || 'T' || b.measurement_time)
      < (e.first_dose_date || 'T' || e.first_dose_time)
    )
  )
)
SELECT participant_id, visit,
COUNT(*) AS reading_rows,
COUNT(systolic_bp) AS usable_readings,
CASE
WHEN COUNT(*) = 2 AND COUNT(systolic_bp) = 2
THEN AVG(systolic_bp)
END AS visit_mean
FROM eligible_readings
GROUP BY participant_id, visit
ORDER BY participant_id, visit;
