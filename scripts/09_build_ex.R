# Read the exposure file.
exposure <- read.csv(
  "data/raw/exposure.csv",
  colClasses = c(participant_id = "character")
)

# Create one row per recorded treatment course.
ex <- data.frame(
  STUDYID = "SBP-101",
  DOMAIN = "EX",
  USUBJID = paste("SBP-101", exposure$participant_id, sep = "-"),
  EXTRT = exposure$actual_treatment,
  EXSTDTC = paste(exposure$first_dose_date, exposure$first_dose_time, sep = "T"),
  EXENDTC = exposure$last_dose_date
)

# Leave the end date blank when it comes before the start date.
bad_end_date <- which(exposure$last_dose_date < exposure$first_dose_date)
ex$EXENDTC[bad_end_date] <- NA_character_

# Add the record number, route, and frequency.
stopifnot(anyDuplicated(ex$USUBJID) == 0L)
ex$EXSEQ <- 1L
ex$EXROUTE <- unname(c(Oral = "ORAL")[exposure$route])
ex$EXDOSFRQ <- unname(c("Once daily" = "QD")[exposure$frequency])

# Save the practice exposure dataset.
stopifnot(!anyNA(ex$EXROUTE), !anyNA(ex$EXDOSFRQ))
dir.create("data/sdtm", showWarnings = FALSE)
write.csv(ex, "data/sdtm/ex.csv", row.names = FALSE, na = "")

print(nrow(ex))

# Check participant 064.
print(ex[ex$USUBJID == "SBP-101-064", ])
