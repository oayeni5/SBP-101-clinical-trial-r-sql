-- Build one Week 12 result per randomized participant
SELECT
'SBP-101-' || r.participant_id AS USUBJID,
r.assigned_treatment AS TRTP,
b.visit_mean AS BASE,
w.visit_mean AS AVAL,
w.visit_mean - b.visit_mean AS CHG,
CASE
WHEN b.visit_mean IS NOT NULL AND w.visit_mean IS NOT NULL THEN 'Y'
END AS ANL01FL
FROM randomization AS r
LEFT JOIN bp_visit_means AS b
ON r.participant_id = b.participant_id AND b.visit = 'Day 1'
LEFT JOIN bp_visit_means AS w
ON r.participant_id = w.participant_id AND w.visit = 'Week 12'
ORDER BY r.participant_id;
