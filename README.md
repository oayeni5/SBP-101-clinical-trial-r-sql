# SBP-101 | Clinical trial programming in R and SQL

SBP-101 is a synthetic, two-arm, randomized study of systolic blood
pressure over 12 weeks. It follows 120 fictional participants assigned
to Study Drug A or Placebo.

I built five practice SDTM datasets and two analysis datasets, ADSL and
ADVS. I used R and admiral for analysis programming and SQLite to
independently rebuild and check the Week 12 endpoint.

## Results

### Week 12 treatment effect

Study Drug A had a **6.69 mmHg greater reduction** in systolic blood pressure
than placebo at Week 12 after adjusting for baseline. The estimated difference
(Study Drug A minus placebo) was **−6.69 mmHg** with a **95% confidence
interval of −8.83 to −4.55 mmHg**.

![Adjusted Week 12 treatment difference and 95% confidence interval](outputs/week12_treatment_effect.png)

[Primary results CSV](outputs/week12_primary_results.csv)

### Participants in the Week 12 analysis

| Assigned treatment | Randomized | Included in the model | Missing a usable Week 12 result |
|---|---:|---:|---:|
| Study Drug A | 60 | 56 | 4 |
| Placebo | 60 | 58 | 2 |
| **Total** | **120** | **114** | **6** |

The model used participants with usable baseline and Week 12 averages. Five
participants had no Week 12 blood pressure records. One had a missing systolic
reading. The Week 12 average required two usable systolic readings.

[Missing Week 12 listing](outputs/missing_week12_listing.csv)

### Blood pressure over time

This figure shows the observed mean systolic blood pressure at each visit
by assigned treatment.

![Observed mean systolic blood pressure by assigned treatment and visit](outputs/mean_systolic_bp_by_visit.png)

### Safety summary

The safety analysis grouped participants by the treatment they received.
The chart shows the percentage in each group with at least one recorded
adverse event.

![Participants with at least one recorded adverse event by treatment received](outputs/safety_adverse_events.png)

[Safety summary CSV](outputs/safety_summary.csv)

## How I checked the data and results

- Logged duplicate records, missing readings, and conflicting dose dates.
- Linked each ADVS visit result to the VS rows and raw source IDs used
  to calculate it.
- Rebuilt the Week 12 endpoint from the raw data in SQL. SQL and R agreed
  for all 120 participants on treatment, baseline, Week 12 average,
  change from baseline, and primary analysis inclusion.

[Issue log](docs/SBP-101_issue_log.md)
[Source trace file](data/adam/advs_trace.csv) ·
[SQL versus R comparison](data/qc/week12_sql_vs_r.csv)

## Run the project

Open `SBP-101.Rproj` in RStudio. Install the packages if needed:

    install.packages(c("admiral", "DBI", "RSQLite", "rlang"))

From the project folder, run:

    source("run_all.R")

The runner uses the included synthetic CSVs and rebuilds the datasets,
validation results, tables, listing, and figure. See
[session_info.txt](outputs/session_info.txt) for R and package versions.
To recreate the raw files, run `source("scripts/01_generate_data.R")`
from the project folder before running `run_all.R`.

## Study documents and references

- [Study protocol](docs/study_protocol.md)
- [Statistical analysis plan](docs/statistical_analysis_plan.md)
- [Raw data dictionary](docs/raw_data_dictionary.md)
- SDTM mappings for [DM](docs/sdtm_dm_mapping.md),
  [EX](docs/sdtm_ex_mapping.md), [VS](docs/sdtm_vs_mapping.md),
  and [AE and DS](docs/sdtm_ae_ds_mapping.md)
- [CDISC SDTM Implementation Guide v3.4](https://www.cdisc.org/standards/foundational/sdtmig/sdtmig-v3-4)
- [CDISC ADaM Implementation Guide v1.3](https://www.cdisc.org/standards/foundational/adam/adamig-v1-3)
- [CDISC controlled terminology](https://www.cdisc.org/standards/terminology/controlled-terminology)
- [Pharmaverse admiral](https://pharmaverse.github.io/admiral/)
- [ADSL and ADVS derivations](docs/adam_derivations.md)

All participants, treatments, and results are fictional. The datasets
use selected SDTM and ADaM fields for an educational project. Examples
of simplifications include course-level exposure records, adverse
events without medical dictionary coding, and CSV exports.
