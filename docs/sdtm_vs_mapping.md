# SBP-101 VS mapping specification

Source: `data/raw/blood_pressure.csv`  
Output: `data/sdtm/vs.csv`  
Script: `scripts/10_build_vs.R`  
Structure: One row per blood pressure test result. Each working reading
produces one systolic row and one diastolic row.

| VS column | Source or rule |
|---|---|
| `STUDYID` | Set to `SBP-101`. |
| `DOMAIN` | Set to `VS`. |
| `USUBJID` | Join `SBP-101` and the raw `participant_id` with a hyphen. |
| `VISIT` | Copy the raw `visit` label. |
| `VISITNUM` | Map Screening, Day 1, Week 4, Week 8, and Week 12 to 1 through 5. |
| `VSDTC` | Join `measurement_date` and `measurement_time` with `T`. |
| `VSSPID` | Copy `source_record_id` to both test rows. |
| `VSTESTCD` | Use `SYSBP` for `systolic_bp` and `DIABP` for `diastolic_bp`. |
| `VSTEST` | Use `Systolic Blood Pressure` or `Diastolic Blood Pressure`, based on the test code. |
| `VSORRES` | Copy the original test result as text. Leave missing results blank. |
| `VSSEQ` | Number the VS rows within each participant after stacking the tests. |
| `VSSTRESC` | Copy `VSORRES`. The results are already in the standard unit. |
| `VSSTRESN` | Convert `VSORRES` to a number. Keep missing values missing. |
| `VSORRESU` | Copy the raw unit, `mmHg`. |
| `VSSTRESU` | Use `mmHg` when the numeric result is present. Otherwise, leave blank. |
| `VSPOS` | Map `Seated` to `SITTING`. |

For BP-001, keep one copy of the exact duplicate in the working data.
For BP-002, keep the systolic result blank because the reason for the missing
value is unresolved.