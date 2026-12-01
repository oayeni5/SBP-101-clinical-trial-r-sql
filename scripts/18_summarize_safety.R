# Read the analysis and event data.
adsl <- read.csv("data/adam/adsl.csv", na.strings = "")
ae <- read.csv("data/sdtm/ae.csv", na.strings = "")
ds <- read.csv("data/sdtm/ds.csv", na.strings = "")

# Find events in the safety population and date range.
safety <- subset(adsl, SAFFL == "Y")
study_end <- subset(ds, DSSCAT == "STUDY PARTICIPATION")

first_dose <- as.Date(safety$TRTSDT[match(ae$USUBJID, safety$USUBJID)])
end_date <- as.Date(study_end$DSSTDTC[match(ae$USUBJID, study_end$USUBJID)])
onset <- as.Date(ae$AESTDTC)
keep <- !is.na(first_dose) & onset >= first_dose & onset <= end_date
safety_events <- ae[which(keep), ]

# Count participants with at least one event.
groups <- c("Study Drug A", "Placebo")
actual_group <- factor(safety$TRT01A, levels = groups)
has_event <- safety$USUBJID %in% safety_events$USUBJID

safety_results <- data.frame(
  treatment_received = groups,
  safety_n = as.integer(table(actual_group)),
  with_at_least_one_event = as.integer(table(actual_group[has_event]))
)
safety_results$percent <- round(
  100 * safety_results$with_at_least_one_event / safety_results$safety_n, 1
)

dir.create("outputs", showWarnings = FALSE)
write.csv(safety_results, "outputs/safety_summary.csv", row.names = FALSE)
print(safety_results)
