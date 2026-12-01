# Load the raw blood pressure data.
raw_bp <- read.csv(
  "data/raw/blood_pressure.csv",
  colClasses = c(participant_id = "character")
)

# Open a temporary database and load the table.
con <- DBI::dbConnect(RSQLite::SQLite(), ":memory:")
DBI::dbWriteTable(con, "raw_bp", raw_bp)

# Check for duplicate readings.
sql <- paste(readLines("scripts/03_check_duplicate_bp.sql"), collapse = "\n")
print(DBI::dbGetQuery(con, sql))

# Check for missing Week 12 readings.
sql <- paste(readLines("scripts/05_check_missing_week12_bp.sql"), collapse = "\n")
print(DBI::dbGetQuery(con, sql))

# Load the tables needed for the Week 12 check.
randomization <- read.csv(
  "data/raw/randomization.csv",
  colClasses = c(participant_id = "character")
)
disposition <- read.csv(
  "data/raw/disposition.csv",
  colClasses = c(participant_id = "character")
)
DBI::dbWriteTable(con, "randomization", randomization)
DBI::dbWriteTable(con, "disposition", disposition)

# Check for participants with no Week 12 rows.
sql <- paste(readLines("scripts/06_check_missing_week12_visits.sql"), collapse = "\n")
print(DBI::dbGetQuery(con, sql))

# Load exposure and check the dose dates.
exposure <- read.csv(
  "data/raw/exposure.csv",
  colClasses = c(participant_id = "character")
)
DBI::dbWriteTable(con, "exposure", exposure)

sql <- paste(readLines("scripts/07_check_exposure_dates.sql"), collapse = "\n")
print(DBI::dbGetQuery(con, sql))

# Calculate the visit averages in SQL.
sql <- paste(readLines("scripts/15_sql_bp_visit_means.sql"), collapse = "\n")
sql_visit_means <- DBI::dbGetQuery(con, sql)
print(sql_visit_means[sql_visit_means$participant_id == "015", ])

# Use the SQL visit averages to build the Week 12 endpoint.
DBI::dbWriteTable(con, "bp_visit_means", sql_visit_means)

sql <- paste(readLines("scripts/16_sql_week12_endpoint.sql"), collapse = "\n")
sql_week12 <- DBI::dbGetQuery(con, sql)

print(nrow(sql_week12))
print(table(sql_week12$TRTP, sql_week12$ANL01FL, useNA = "ifany"))

DBI::dbDisconnect(con)

# Read the saved R analysis datasets.
adsl_qc <- read.csv("data/adam/adsl.csv", na.strings = "")
advs_qc <- read.csv("data/adam/advs.csv", na.strings = "")

# Check that SQL and ADSL have the same participants.
ids <- sql_week12$USUBJID
stopifnot(
  anyDuplicated(ids) == 0L,
  anyDuplicated(adsl_qc$USUBJID) == 0L,
  setequal(ids, adsl_qc$USUBJID)
)

# Line up the R records in the same order as SQL.
r_subject <- adsl_qc[match(ids, adsl_qc$USUBJID), ]
r_baseline <- advs_qc[advs_qc$AVISITN == 0L, ]
r_week12 <- advs_qc[advs_qc$AVISITN == 12L, ]
week12_row <- match(ids, r_week12$USUBJID)

# Use the baseline row when there is no Week 12 row.
r_base <- r_baseline$AVAL[match(ids, r_baseline$USUBJID)]
r_treatment <- r_subject$TRT01P
has_week12 <- !is.na(week12_row)
r_base[has_week12] <- r_week12$BASE[week12_row[has_week12]]
r_treatment[has_week12] <- r_week12$TRTP[week12_row[has_week12]]

# Count two missing values as a match.
same_value <- function(x, y) {
  (is.na(x) & is.na(y)) | (!is.na(x) & !is.na(y) & x == y)
}

comparison <- data.frame(
  USUBJID = ids,
  treatment_match = same_value(sql_week12$TRTP, r_treatment),
  baseline_match = same_value(sql_week12$BASE, r_base),
  week12_match = same_value(sql_week12$AVAL, r_week12$AVAL[week12_row]),
  change_match = same_value(sql_week12$CHG, r_week12$CHG[week12_row]),
  flag_match = same_value(sql_week12$ANL01FL, r_week12$ANL01FL[week12_row])
)

# Save the comparison and count participants with a difference.
dir.create("data/qc", showWarnings = FALSE)
write.csv(comparison, "data/qc/week12_sql_vs_r.csv", row.names = FALSE)

has_difference <- rowSums(!comparison[-1]) > 0L
print(c(compared = nrow(comparison), with_differences = sum(has_difference)))
