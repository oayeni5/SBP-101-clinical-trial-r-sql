-- Find participants with no Week 12 blood pressure rows
SELECT r.participant_id, r.assigned_treatment,
       d.status AS study_status, d.reason AS study_reason
FROM randomization AS r
LEFT JOIN raw_bp AS b
  ON r.participant_id = b.participant_id
  AND b.visit = 'Week 12'
LEFT JOIN disposition AS d
  ON r.participant_id = d.participant_id
  AND d.milestone = 'Study participation'
WHERE b.participant_id IS NULL
ORDER BY r.participant_id;
