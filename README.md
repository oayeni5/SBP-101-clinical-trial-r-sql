# SBP-101 | Clinical trial programming in R and SQL

SBP-101 is a synthetic, two-arm, randomized study of systolic blood
pressure over 12 weeks. It follows 120 fictional participants assigned
to Study Drug A or Placebo.

I built five practice SDTM datasets and two analysis datasets, ADSL and
ADVS. I used R and admiral for analysis programming and SQLite to
independently rebuild and check the Week 12 endpoint.

## Results

| Assigned treatment | Randomized | Included in the Week 12 model |
|---|---:|---:|
| Study Drug A | 60 | 56 |
| Placebo | 60 | 58 |

The baseline-adjusted difference in Week 12 systolic blood pressure
change was **−6.69 mmHg** for Study Drug A minus Placebo
(95% confidence interval **−8.83 to −4.55 mmHg**).
The model used 114 participants with usable baseline and Week 12 averages.

[Primary results](outputs/week12_primary_results.csv) ·
[Safety summary](outputs/safety_summary.csv) ·
[Missing Week 12 listing](outputs/missing_week12_listing.csv)

![Observed mean systolic blood pressure by assigned treatment and visit](outputs/mean_systolic_bp_by_visit.png)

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
