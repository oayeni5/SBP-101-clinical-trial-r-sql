# Read the adverse event file.
adverse_events <- read.csv(
  "data/raw/adverse_events.csv",
  colClasses = c(participant_id = "character")
)

# Map the reported events.
serious_codes <- c(Yes = "Y", No = "N")
ae <- data.frame(
  STUDYID = "SBP-101",
  DOMAIN = "AE",
  USUBJID = paste("SBP-101", adverse_events$participant_id, sep = "-"),
  AESPID = adverse_events$event_id,
  AETERM = adverse_events$reported_term,
  AESTDTC = adverse_events$onset_date,
  AEENDTC = adverse_events$end_date,
  AESEV = toupper(adverse_events$severity),
  AESER = unname(serious_codes[adverse_events$serious])
)

# Number events within each participant.
ae$AESEQ <- ave(seq_len(nrow(ae)), ae$USUBJID, FUN = seq_along)

# Check and save AE.
stopifnot(
  anyDuplicated(ae[c("USUBJID", "AESEQ")]) == 0L,
  !anyNA(ae$AESER),
  all(ae$AEENDTC >= ae$AESTDTC)
)
dir.create("data/sdtm", showWarnings = FALSE)
write.csv(ae, "data/sdtm/ae.csv", row.names = FALSE, na = "")

print(nrow(ae))
print(table(ae$AESEV, ae$AESER))
