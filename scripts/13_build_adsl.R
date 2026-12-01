# Read the saved demographics dataset.
dm <- read.csv(
  "data/sdtm/dm.csv",
  colClasses = c(SUBJID = "character", SITEID = "character"),
  na.strings = ""
)

# Keep one row per participant and add the analysis fields.
adsl <- dm[c("STUDYID", "USUBJID", "SUBJID", "SITEID", "AGE", "SEX", "RACE")]
adsl$TRT01P <- dm$ARM
adsl$TRT01A <- dm$ACTARM
adsl$ITTFL <- ifelse(is.na(adsl$TRT01P), "N", "Y")
adsl$SAFFL <- ifelse(is.na(adsl$TRT01A), "N", "Y")

print(table(ITTFL = adsl$ITTFL, SAFFL = adsl$SAFFL))

# Read exposure and match it to ADSL.
ex <- read.csv("data/sdtm/ex.csv", na.strings = "")
stopifnot(anyDuplicated(ex$USUBJID) == 0L)
ex_row <- match(adsl$USUBJID, ex$USUBJID)

# Add the first dose date and time and the last dose date.
adsl$TRTSDTM <- as.POSIXct(
  ex$EXSTDTC[ex_row], format = "%Y-%m-%dT%H:%M", tz = "UTC"
)
adsl$TRTSDT <- as.Date(adsl$TRTSDTM, tz = "UTC")
adsl$TRTEDT <- as.Date(ex$EXENDTC[ex_row])

# Check and save ADSL.
stopifnot(
  nrow(adsl) == 120L,
  anyDuplicated(adsl$USUBJID) == 0L,
  all((adsl$SAFFL == "Y") == !is.na(ex_row))
)
dir.create("data/adam", showWarnings = FALSE)
write.csv(adsl, "data/adam/adsl.csv", row.names = FALSE, na = "")

print(adsl[adsl$SUBJID == "064",
           c("USUBJID", "SAFFL", "TRTSDTM", "TRTEDT")])
