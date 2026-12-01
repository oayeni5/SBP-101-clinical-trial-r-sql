# SBP-101. Review the synthetic blood pressure extract.
raw_bp <- read.csv(
  "data/raw/blood_pressure.csv",
  colClasses = c(participant_id = "character")
)

# Show later rows that repeat a reading key.
reading_key <- raw_bp[c("participant_id", "visit", "reading_no")]
print(raw_bp[duplicated(reading_key), ])

# BP-001. Keep one copy of each exact row in the working dataset.
bp_working <- unique(raw_bp)

print(c(
  raw_rows = nrow(raw_bp),
  working_rows = nrow(bp_working)
))