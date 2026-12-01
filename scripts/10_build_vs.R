# Read the blood pressure file and remove exact copies.
raw_bp <- read.csv(
  "data/raw/blood_pressure.csv",
  colClasses = c(participant_id = "character")
)
bp_working <- unique(raw_bp)

# Number the visits in study order.
visit_numbers <- c("Screening" = 1L, "Day 1" = 2L,
                   "Week 4" = 3L, "Week 8" = 4L, "Week 12" = 5L)

# Keep the fields shared by both tests.
bp_ids <- data.frame(
  USUBJID = paste("SBP-101", bp_working$participant_id, sep = "-"),
  VISIT = bp_working$visit,
  VISITNUM = unname(visit_numbers[bp_working$visit]),
  VSDTC = paste(bp_working$measurement_date,
                bp_working$measurement_time, sep = "T"),
  VSSPID = bp_working$source_record_id
)

# Make a row for each systolic and diastolic result.
systolic <- transform(bp_ids,
                      VSTESTCD = "SYSBP",
                      VSORRES = as.character(bp_working$systolic_bp)
)
diastolic <- transform(bp_ids,
                       VSTESTCD = "DIABP",
                       VSORRES = as.character(bp_working$diastolic_bp)
)

vs <- rbind(systolic, diastolic)

# Number the VS rows within each participant.
vs$VSSEQ <- ave(seq_len(nrow(vs)), vs$USUBJID, FUN = seq_along)

# Add the full test names and numeric results.
test_names <- c(
  SYSBP = "Systolic Blood Pressure",
  DIABP = "Diastolic Blood Pressure"
)
vs$VSTEST <- unname(test_names[vs$VSTESTCD])
vs$VSSTRESN <- as.numeric(vs$VSORRES)

# Check the reading with a missing systolic value.
print(vs[vs$VSSPID == "BP0990",
         c("VSTESTCD", "VSTEST", "VSORRES", "VSSTRESN")])

print(vs[vs$VSSPID == "BP0816", ])

# Add the study, position, and units.
vs$STUDYID <- "SBP-101"
vs$DOMAIN <- "VS"
positions <- c(Seated = "SITTING")
vs$VSPOS <- rep(unname(positions[bp_working$position]), times = 2L)

stopifnot(all(bp_working$unit == "mmHg"))
vs$VSORRESU <- rep(bp_working$unit, times = 2L)
vs$VSSTRESC <- vs$VSORRES
vs$VSSTRESU <- ifelse(is.na(vs$VSSTRESN), NA_character_, vs$VSORRESU)

# Check and save the practice VS dataset.
stopifnot(
  nrow(vs) == 2L * nrow(bp_working),
  anyDuplicated(vs[c("USUBJID", "VSSEQ")]) == 0L
)
dir.create("data/sdtm", showWarnings = FALSE)
write.csv(vs, "data/sdtm/vs.csv", row.names = FALSE, na = "")

print(nrow(vs))