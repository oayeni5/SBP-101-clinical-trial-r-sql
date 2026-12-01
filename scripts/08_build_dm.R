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

# Add site and age.
dm$SITEID <- demographics$site_id
dm$AGE <- demographics$age_years
dm$AGEU <- "YEARS"

# Map sex to SDTM codes.
sex_codes <- c(Female = "F", Male = "M")
dm$SEX <- unname(sex_codes[demographics$sex])

# Compare the source values with the codes.
print(table(demographics$sex, dm$SEX, useNA = "ifany"))

# Map race to SDTM values.
race_codes <- c(
  "Asian" = "ASIAN",
  "Black or African American" = "BLACK OR AFRICAN AMERICAN",
  "White" = "WHITE",
  "More than one race" = "MULTIPLE",
  "Not reported" = "NOT REPORTED"
)
dm$RACE <- unname(race_codes[demographics$race])

# Compare the source values with the mapped values.
print(table(demographics$race, dm$RACE, useNA = "ifany"))

# Read the randomization file.
randomization <- read.csv(
  "data/raw/randomization.csv",
  colClasses = c(participant_id = "character")
)

# Match each DM participant to one randomization row.
arm_row <- match(dm$SUBJID, randomization$participant_id)
stopifnot(anyDuplicated(randomization$participant_id) == 0L)
stopifnot(!anyNA(arm_row))

# Add the assigned group and its code.
dm$ARM <- randomization$assigned_treatment[arm_row]
arm_codes <- c("Study Drug A" = "A", "Placebo" = "P")
dm$ARMCD <- unname(arm_codes[dm$ARM])

print(table(dm$ARM, dm$ARMCD, useNA = "ifany"))

# Read the exposure file.
exposure <- read.csv(
  "data/raw/exposure.csv",
  colClasses = c(participant_id = "character")
)

# Match participants to their recorded treatment.
stopifnot(anyDuplicated(exposure$participant_id) == 0L)
exposure_row <- match(dm$SUBJID, exposure$participant_id)
dm$ACTARM <- exposure$actual_treatment[exposure_row]
dm$ACTARMCD <- unname(arm_codes[dm$ACTARM])

# Record why the actual arm is blank.
dm$ARMNRS <- ifelse(is.na(exposure_row), "ASSIGNED, NOT TREATED", NA_character_)

print(table(dm$ARM, dm$ACTARM, useNA = "ifany"))

# Check participant 015.
print(dm[dm$SUBJID == "015", ])

# Check that DM has one row per participant.
stopifnot(
  nrow(dm) == nrow(demographics),
  !anyNA(dm$USUBJID),
  anyDuplicated(dm$USUBJID) == 0L
)

# Save the practice DM dataset.
dir.create("data/sdtm", showWarnings = FALSE)
write.csv(dm, "data/sdtm/dm.csv", row.names = FALSE, na = "")

print(nrow(dm))
