# Read the demographics file.
demographics <- read.csv(
  "data/raw/demographics.csv",
  colClasses = c(participant_id = "character", site_id = "character")
)

# Create the study and participant IDs.
dm <- data.frame(
  STUDYID = "SBP-101",
  DOMAIN = "DM",
  SUBJID = demographics$participant_id
)
dm$USUBJID <- paste(dm$STUDYID, dm$SUBJID, sep = "-")

# Check participant 015.
print(dm[dm$SUBJID == "015", ])
