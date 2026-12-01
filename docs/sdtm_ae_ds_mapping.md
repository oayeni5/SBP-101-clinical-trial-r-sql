# SBP-101 AE and DS mapping specifications

Both datasets use `SBP-101` for `STUDYID`. `DOMAIN` is `AE` or `DS`.
`USUBJID` joins the study ID and raw `participant_id` with a hyphen.

## Adverse Events (AE)

Source: `data/raw/adverse_events.csv`  
Output: `data/sdtm/ae.csv`  
Script: `scripts/11_build_ae.R`  
Structure: One row per reported event.

| AE column | Source or rule |
|---|---|
| `AESPID` | Copy `event_id`. |
| `AETERM` | Copy `reported_term` as recorded. |
| `AESTDTC`, `AEENDTC` | Copy `onset_date` and `end_date`, respectively. |
| `AESEV` | Convert `severity` to uppercase. |
| `AESER` | Map `Yes` to `Y` and `No` to `N`. |
| `AESEQ` | Number the events within each participant. |

The source contains reported terms only. No medical dictionary coding was done.

## Disposition (DS)

Source: `data/raw/disposition.csv`  
Output: `data/sdtm/ds.csv`  
Script: `scripts/12_build_ds.R`  
Structure: One treatment record and one study participation record per participant.

| DS column | Source or rule |
|---|---|
| `DSCAT` | Set to `DISPOSITION EVENT`. |
| `DSSCAT` | Convert `milestone` to uppercase. |
| `DSTERM` | Use `reason` when present. Otherwise use `status`. If treatment never started, keep the status and reason together. |
| `DSDECOD` | Map `Completed` to `COMPLETED`, `Adverse event` to `ADVERSE EVENT`, `Withdrawal of consent` to `WITHDRAWAL BY SUBJECT`, and `Participant decision` to `OTHER`. |
| `DSSTDTC` | Copy `status_date`. |
| `DSSEQ` | Number the disposition records within each participant. |