-- Check for duplicate blood pressure readings
SELECT participant_id, visit, reading_no, COUNT(*) AS row_count
FROM raw_bp
GROUP BY participant_id, visit, reading_no
HAVING COUNT(*) > 1;
