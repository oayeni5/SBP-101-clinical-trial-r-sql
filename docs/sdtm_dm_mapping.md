# SBP-101 DM mapping specification

Output: `data/sdtm/dm.csv`  
Script: `scripts/08_build_dm.R`  
Structure: One row per participant.

| DM column | Source | Mapping rule |
|---|---|---|
| `STUDYID` | Study protocol | Set to `SBP-101` for all rows. |
| `SUBJID` | `demographics.csv`, `participant_id` | Copy as text to keep leading zeros. |
| `USUBJID` | `STUDYID` and `SUBJID` | Join with a hyphen, such as `SBP-101-015`. |
| `ARM` | `randomization.csv`, `assigned_treatment` | Match by participant ID and copy the assigned treatment. |
| `ACTARM` | `exposure.csv`, `actual_treatment` | Match by participant ID and copy the treatment received. Leave blank if there is no exposure row. |
| `DOMAIN` | SDTM domain name | Set to `DM` for all rows. |
| `SITEID` | `demographics.csv`, `site_id` | Copy as text to keep leading zeros. |
| `AGE` | `demographics.csv`, `age_years` | Copy the numeric age. |
| `AGEU` | Unit of `age_years` | Set to `YEARS`. |
| `SEX` | `demographics.csv`, `sex` | Map `Female` to `F` and `Male` to `M`. |
| `RACE` | `demographics.csv`, `race` | Map `More than one race` to `MULTIPLE`. Use uppercase for the other source labels. |
| `ARMCD` | `ARM` | Map `Study Drug A` to `A` and `Placebo` to `P`. |
| `ACTARMCD` | `ACTARM` | Use the same treatment codes as `ARMCD`. Leave blank when `ACTARM` is blank. |
| `ARMNRS` | Match to `exposure.csv` | Set to `ASSIGNED, NOT TREATED` when there is no exposure row. Otherwise, leave blank. |

This practice dataset covers selected DM fields. The synthetic source has no
ethnicity field or details about which races were reported as `MULTIPLE`.
