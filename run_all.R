# Run the project from the saved synthetic data.
scripts <- c(
  "02_audit_blood_pressure.R",
  "08_build_dm.R",
  "09_build_ex.R",
  "10_build_vs.R",
  "11_build_ae.R",
  "12_build_ds.R",
  "13_build_adsl.R",
  "14_build_advs.R",
  "04_run_sql_checks.R",
  "17_analyze_week12.R",
  "18_summarize_safety.R",
  "19_plot_blood_pressure.R",
  "20_list_missing_week12.R",
  "plot_week12_effect.R",
  "plot_safety_summary.R"
)

for (script in scripts) {
  message("Running ", script)
  source(file.path("scripts", script),
         local = new.env(parent = parent.env(globalenv())))
}

# Save the R and package versions used for this run.
capture.output(sessionInfo(), file = "outputs/session_info.txt")

# Check the SQL comparison and the files linked in the README.
qc <- read.csv("data/qc/week12_sql_vs_r.csv")
stopifnot(
  nrow(qc) == 120L,
  anyDuplicated(qc$USUBJID) == 0L,
  all(as.matrix(qc[-1]))
)

required_files <- c(
  "docs/SBP-101_issue_log.md",
  "docs/study_protocol.md",
  "docs/statistical_analysis_plan.md",
  "docs/raw_data_dictionary.md",
  "docs/adam_derivations.md",
  "docs/data_review_answer_key.md",
  "outputs/week12_primary_results.csv",
  "outputs/safety_summary.csv",
  "outputs/missing_week12_listing.csv",
  "outputs/mean_systolic_bp_by_visit.png",
  "outputs/week12_treatment_effect.png",
  "outputs/safety_adverse_events.png",
  "outputs/session_info.txt"
)

missing_files <- required_files[!file.exists(required_files)]
if (length(missing_files) > 0L) {
  stop("Missing files: ", paste(missing_files, collapse = ", "))
}

message("Project run complete.")
