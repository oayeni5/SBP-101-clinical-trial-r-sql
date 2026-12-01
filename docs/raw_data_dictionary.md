# SBP-101 raw data dictionary

## blood_pressure.csv

One row represents one recorded blood pressure reading at a visit.

| Column | Meaning | Type in R | Expected values or format |
|---|---|---|---|
| `participant_id` | Identifies the participant | Text | Three digits stored as text, such as `015` |
| `reading_no` | Order of the reading within the visit | Integer | `1` or `2` |
| `source_record_id` | Identifies the original reading in the source file | Text | `BP` followed by four digits, such as `BP0990` |
| `visit` | Study visit when the reading was taken | Text | `Screening`, `Day 1`, `Week 4`, `Week 8`, or `Week 12` |
| `systolic_bp` | Systolic blood pressure reading | Integer | Whole number in mmHg. May be missing. |
| `measurement_date` | Date the reading was taken | Text | `YYYY-MM-DD` |
| `measurement_time` | Time the reading was taken | Text | `HH:MM` in 24-hour time |
| `position` | Participant's position during the reading | Text | `Seated` |
| `unit` | Unit used for both blood pressure values | Text | `mmHg` |
| `diastolic_bp` | Diastolic blood pressure reading | Integer | Whole number in mmHg |

## Other raw files

Keep participant IDs and site IDs as text so leading zeros are preserved.
Dates use `YYYY-MM-DD`. Times use `HH:MM` in 24-hour time.

| File | Column | Meaning and expected values |
|---|---|---|
| `demographics.csv` | `participant_id` | Participant ID, such as `015`. One row per participant. |
| `demographics.csv` | `site_id` | Site ID. `01`, `02`, or `03`. |
| `demographics.csv` | `age_years` | Age in whole years. |
| `demographics.csv` | `sex` | Recorded value. `Female` or `Male`. |
| `demographics.csv` | `race` | Recorded label. `Asian`, `Black or African American`, `White`, `More than one race`, or `Not reported`. |
| `randomization.csv` | `participant_id` | Participant ID. One row per randomized participant. |
| `randomization.csv` | `randomization_date`, `randomization_time` | Date and time of treatment assignment. |
| `randomization.csv` | `assigned_treatment` | Assigned treatment. `Study Drug A` or `Placebo`. |
| `exposure.csv` | `participant_id` | Participant ID. One row per participant who received a dose. |
| `exposure.csv` | `actual_treatment` | Treatment received. `Study Drug A` or `Placebo`. |
| `exposure.csv` | `first_dose_date`, `first_dose_time` | Recorded date and time of the first dose. |
| `exposure.csv` | `last_dose_date` | Recorded date of the last dose. See issue `EX-001` for the conflicting date. |
| `exposure.csv` | `route`, `frequency` | Recorded route and schedule. `Oral` and `Once daily`. |
| `exposure.csv` | `doses_taken` | Total number of doses recorded as taken. |
| `adverse_events.csv` | `participant_id` | ID of the participant who reported the event. |
| `adverse_events.csv` | `event_id` | Source event ID, such as `AE001`. One row per event. |
| `adverse_events.csv` | `reported_term` | Event wording as recorded. |
| `adverse_events.csv` | `onset_date`, `end_date` | Recorded start and end dates of the event. |
| `adverse_events.csv` | `severity`, `serious` | Intensity (`Mild` or `Moderate`) and seriousness (`Yes` or `No`), recorded separately. |
| `disposition.csv` | `participant_id` | Participant ID. Two rows per participant in this study. |
| `disposition.csv` | `milestone` | `Study treatment` or `Study participation`. |
| `disposition.csv` | `status` | Recorded status. `Completed`, `Discontinued`, or `Not started`. |
| `disposition.csv` | `reason` | Reason for the status, when recorded. May be blank. |
| `disposition.csv` | `status_date` | Date of the recorded status. |
