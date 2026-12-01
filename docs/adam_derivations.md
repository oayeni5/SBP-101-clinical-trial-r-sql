# SBP-101 ADSL and ADVS derivations

## ADSL

One row per participant. Built by `scripts/13_build_adsl.R`.

| Field | Source and rule |
|---|---|
| `TRT01P`, `TRT01A` | Copy assigned treatment (`ARM`) and actual treatment (`ACTARM`) from DM. |
| `ITTFL` | Set to `Y` for randomized participants. All 120 participants in this study were randomized. |
| `SAFFL` | Set to `Y` if the participant received at least one dose. Check this against the EX records. |
| `TRTSDTM`, `TRTSDT` | Match EX by `USUBJID`. Read the recorded first dose date and time, then take the date part for `TRTSDT`. |
| `TRTEDT` | Use the last dose date from EX. Leave it missing for participant `064` while issue `EX-001` is open. |

## ADVS

One row per participant and analysis visit for mean systolic blood pressure,
where visit records are available. Built by `scripts/14_build_advs.R`.

| Field | Source and rule |
|---|---|
| `PARAMCD`, `PARAM` | Use `SYSBP` for mean systolic blood pressure in mmHg. |
| `AVISIT`, `AVISITN` | Use the recorded visits. Map Day 1 to Baseline (0) and Weeks 4, 8, and 12 to 4, 8, and 12. |
| `AVAL` | Average the two available systolic values from VS. For Day 1, use predose readings for dosed participants and scheduled Day 1 readings for participants who never received treatment. |
| `ABLFL`, `BASE` | Flag a usable baseline average with `Y`. Use admiral to carry that value to the participant's other visits for the same parameter. |
| `CHG` | Subtract `BASE` from `AVAL` at follow-up visits. Leave blank if either value is missing. |
| `TRTP`, `TRTA`, `ITTFL` | Copy assigned treatment, actual treatment, and the efficacy population flag from ADSL. |
| `ANL01FL` | Set to `Y` for Week 12 efficacy rows with a baseline and a change value. Otherwise, leave blank. |

## Worked trace example

Participant `015` had Day 1 systolic readings of 152 and 148. The raw
source IDs `BP0269` and `BP0270` lead to VS and then to the ADVS baseline
of 150 mmHg. At Week 12, `BP0989` had a result of 140 and `BP0990`
was blank. The Week 12 average and change stayed missing.

See [advs_trace.csv](../data/adam/advs_trace.csv) for the source records
behind each visit average.
