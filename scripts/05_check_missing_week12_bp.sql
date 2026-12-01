-- Find Week 12 readings with a missing systolic value
SELECT participant_id, visit, reading_no, source_record_id
FROM raw_bp
WHERE visit = 'Week 12'
  AND systolic_bp IS NULL;

  
