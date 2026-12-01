# Read the saved analysis and disposition datasets.
adsl <- read.csv("data/adam/adsl.csv", na.strings = "")
advs <- read.csv("data/adam/advs.csv", na.strings = "")
ds <- read.csv("data/sdtm/ds.csv", na.strings = "")

# Match randomized participants to their Week 12 and study records.
randomized <- subset(adsl, ITTFL == "Y")
week12 <- subset(advs, AVISITN == 12L)
study_status <- subset(ds, DSSCAT == "STUDY PARTICIPATION")
visit_row <- match(randomized$USUBJID, week12$USUBJID)
status_row <- match(randomized$USUBJID, study_status$USUBJID)

# List participants with no usable Week 12 average.
missing_week12 <- is.na(week12$AVAL[visit_row])
listing <- data.frame(
  participant = randomized$USUBJID[missing_week12],
  assigned_treatment = randomized$TRT01P[missing_week12],
  week12_finding = ifelse(is.na(visit_row[missing_week12]),
                          "No Week 12 rows", "Incomplete readings"),
  recorded_study_disposition = study_status$DSTERM[status_row[missing_week12]]
)

dir.create("outputs", showWarnings = FALSE)
write.csv(listing, "outputs/missing_week12_listing.csv", row.names = FALSE)
print(listing)
