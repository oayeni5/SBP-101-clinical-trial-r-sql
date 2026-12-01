# SBP-101 data issue log

All records are synthetic. This log records findings from the raw data review, the evidence used to investigate them, and the current handling decision.

| Issue | Source record | Finding and verification | Query or decision | Status |
|---|---|---|---|---|
| BP-001 | `blood_pressure.csv`. Participant `048`, Week 8, reading 2, source ID `BP0816`. | R and SQL flagged the same repeated key. The two rows match in every column. The raw extract had 1,191 rows. The working dataset had 1,190 after removing the extra copy. | Preserve the raw CSV. Carry one copy forward in the working dataset. | Resolved in working data |
| BP-002 | `blood_pressure.csv`. Participant `015`, Week 12, reading 2, source ID `BP0990`. | SQL found a reading row with a blank systolic value. | Ask whether the second systolic reading was taken and request the verified value if available. Leave the source value blank. Apply the practice two-reading rule, so the Week 12 average and change stay missing unless the missing reading is verified. | Open |
| BP-003 | `randomization.csv`, `blood_pressure.csv`, and `disposition.csv`. Participants `043`, `078`, and `118`. | SQL found no Week 12 blood pressure rows for these randomized participants. Their study participation status is Completed and the reviewed records give no reason for the missing readings. | Ask whether Week 12 measurements were taken and whether the source records can be verified. Retain the recorded study status. Week 12 averages and changes remain missing. | Open |
| EX-001 | `exposure.csv`. Participant `064`. | SQL flagged a last dose date of 2025-01-09, one day before the recorded first dose date of 2025-01-10. | Ask the study team to verify both dates against the dosing record. Preserve both raw dates. Leave the corrected last dose date unresolved and withhold calculations that require the confirmed last dose date. | Open |

## Other Week 12 findings

Participants `033` and `089` also have no Week 12 blood pressure rows. Their disposition records show that both left the study and give withdrawal of consent as the reason. Keep them in the randomized efficacy population. Their Week 12 changes are missing.
