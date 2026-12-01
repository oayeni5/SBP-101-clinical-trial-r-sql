# SBP-101 EX mapping specification

Output: `data/sdtm/ex.csv`  
Script: `scripts/09_build_ex.R`  
Structure: One row per recorded treatment course.

| EX column | Source | Mapping rule |
|---|---|---|
| `STUDYID` | Study protocol | Set to `SBP-101`. |
| `DOMAIN` | SDTM domain name | Set to `EX`. |
| `USUBJID` | `exposure.csv`, `participant_id` | Join the study ID and participant ID with a hyphen. |
| `EXTRT` | `exposure.csv`, `actual_treatment` | Copy the treatment received. |
| `EXSTDTC` | `first_dose_date`, `first_dose_time` | Join the recorded date and time with `T`. |
| `EXENDTC` | `last_dose_date`, `first_dose_date` | Copy the last dose date. Leave blank if it comes before the first dose date. See issue `EX-001`. |
| `EXSEQ` | Exposure row per participant | Set to `1` after checking that each participant has one exposure row. |
| `EXROUTE` | `exposure.csv`, `route` | Map `Oral` to `ORAL`. |
| `EXDOSFRQ` | `exposure.csv`, `frequency` | Map `Once daily` to `QD`. |

The synthetic source gives a treatment course summary and the total number of
doses taken. It does not give the amount or timing of each individual dose.
