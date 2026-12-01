# Read the disposition file.
disposition <- read.csv(
  "data/raw/disposition.csv",
  colClasses = c(participant_id = "character"),
  na.strings = ""
)

# Use the reason when one was recorded.
event_term <- ifelse(is.na(disposition$reason),
                     disposition$status, disposition$reason)
term_codes <- c(
  "Completed" = "COMPLETED",
  "Adverse event" = "ADVERSE EVENT",
  "Withdrawal of consent" = "WITHDRAWAL BY SUBJECT",
  "Participant decision" = "OTHER"
)

# Keep the status and reason when treatment never started.
reported_term <- event_term
not_started <- disposition$status == "Not started"
reported_term[not_started] <- paste(
  disposition$status[not_started], event_term[not_started], sep = ": "
)

# Map the disposition records.
ds <- data.frame(
  STUDYID = "SBP-101",
  DOMAIN = "DS",
  USUBJID = paste("SBP-101", disposition$participant_id, sep = "-"),
  DSCAT = "DISPOSITION EVENT",
  DSSCAT = toupper(disposition$milestone),
  DSTERM = reported_term,
  DSDECOD = unname(term_codes[event_term]),
  DSSTDTC = disposition$status_date
)
ds$DSSEQ <- ave(seq_len(nrow(ds)), ds$USUBJID, FUN = seq_along)

# Check and save DS.
stopifnot(
  !anyNA(ds$DSDECOD),
  anyDuplicated(ds[c("USUBJID", "DSSCAT")]) == 0L,
  all(table(ds$USUBJID) == 2L)
)
dir.create("data/sdtm", showWarnings = FALSE)
write.csv(ds, "data/sdtm/ds.csv", row.names = FALSE, na = "")

print(nrow(ds))
print(ds[ds$USUBJID == "SBP-101-015", c("DSSCAT", "DSTERM", "DSDECOD")])
