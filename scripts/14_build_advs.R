# Read the saved datasets.
vs <- read.csv("data/sdtm/vs.csv", na.strings = "")
adsl <- read.csv("data/adam/adsl.csv", na.strings = "")

# Keep Day 1 systolic readings.
day1 <- vs[vs$VISIT == "Day 1" & vs$VSTESTCD == "SYSBP", ]
subject_row <- match(day1$USUBJID, adsl$USUBJID)
stopifnot(!anyNA(subject_row))

# Compare the reading time with the first dose time.
reading_time <- as.POSIXct(day1$VSDTC, format = "%Y-%m-%dT%H:%M", tz = "UTC")
first_dose <- as.POSIXct(adsl$TRTSDTM[subject_row],
                         format = "%Y-%m-%d %H:%M:%S", tz = "UTC")
never_dosed <- adsl$SAFFL[subject_row] == "N"
keep <- never_dosed | (!is.na(first_dose) & reading_time < first_dose)
day1 <- day1[which(keep), ]

# Average two usable readings for each participant.
mean_two <- function(x) {
  if (length(x) == 2L && !anyNA(x)) mean(x) else NA_real_
}
baseline <- tapply(day1$VSSTRESN, day1$USUBJID, mean_two)

print(baseline["SBP-101-015"])

# Average the Week 12 systolic readings.
week12 <- vs[vs$VISIT == "Week 12" & vs$VSTESTCD == "SYSBP", ]
week12_avg <- tapply(week12$VSSTRESN, week12$USUBJID, mean_two)

# Match the averages to each participant.
week12_check <- data.frame(
  USUBJID = adsl$USUBJID,
  has_week12_rows = adsl$USUBJID %in% week12$USUBJID,
  BASE = as.numeric(baseline[match(adsl$USUBJID, names(baseline))]),
  AVAL = as.numeric(week12_avg[match(adsl$USUBJID, names(week12_avg))])
)
week12_check$CHG <- week12_check$AVAL - week12_check$BASE

print(week12_check[week12_check$USUBJID %in%
                     c("SBP-101-015", "SBP-101-033"), ])

# Keep the baseline and follow-up readings.
followup <- vs[vs$VSTESTCD == "SYSBP" &
                 vs$VISIT %in% c("Week 4", "Week 8", "Week 12"), ]
readings <- rbind(day1, followup)

# Make one group per participant and visit.
visit_groups <- split(
  readings, list(readings$USUBJID, readings$VISIT), drop = TRUE
)
visit_numbers <- c("Day 1" = 0L, "Week 4" = 4L,
                   "Week 8" = 8L, "Week 12" = 12L)

# Calculate one average per group.
advs <- do.call(rbind, lapply(visit_groups, function(rows) {
  visit <- rows$VISIT[1]
  data.frame(
    USUBJID = rows$USUBJID[1],
    PARAMCD = "SYSBP",
    PARAM = "Mean Systolic Blood Pressure (mmHg)",
    AVISIT = ifelse(visit == "Day 1", "Baseline", visit),
    AVISITN = unname(visit_numbers[visit]),
    AVAL = mean_two(rows$VSSTRESN)
  )
}))
rownames(advs) <- NULL

print(advs[advs$USUBJID == "SBP-101-015",
           c("USUBJID", "AVISIT", "AVAL")])

# Flag the baseline row when the average is available.
advs$ABLFL <- ifelse(advs$AVISITN == 0L & !is.na(advs$AVAL),
                     "Y", NA_character_)

# Copy the baseline value and calculate change.
advs <- admiral::derive_var_base(
  advs, by_vars = rlang::exprs(USUBJID, PARAMCD)
)
advs <- admiral::derive_var_chg(advs)
advs$CHG[advs$AVISITN == 0L] <- NA_real_

# Sort the visits and check participant 015.
advs <- advs[order(advs$USUBJID, advs$AVISITN), ]
print(advs[advs$USUBJID == "SBP-101-015",
           c("AVISIT", "ABLFL", "AVAL", "BASE", "CHG")])

# Bring over the treatment and population fields.
adsl_row <- match(advs$USUBJID, adsl$USUBJID)
stopifnot(!anyNA(adsl_row))

advs$STUDYID <- adsl$STUDYID[adsl_row]
advs$TRTP <- adsl$TRT01P[adsl_row]
advs$TRTA <- adsl$TRT01A[adsl_row]
advs$ITTFL <- adsl$ITTFL[adsl_row]

# Flag usable Week 12 rows for the primary analysis.
use_in_model <- advs$ITTFL == "Y" & advs$AVISITN == 12L &
  !is.na(advs$BASE) & !is.na(advs$CHG)
advs$ANL01FL <- ifelse(use_in_model, "Y", NA_character_)

# Check and save ADVS.
stopifnot(anyDuplicated(advs[c("USUBJID", "PARAMCD", "AVISITN")]) == 0L)
write.csv(advs, "data/adam/advs.csv", row.names = FALSE, na = "")

print(table(advs$TRTP[use_in_model]))

# Link each visit average to its source readings.
advs_trace <- data.frame(
  USUBJID = readings$USUBJID,
  PARAMCD = readings$VSTESTCD,
  AVISITN = unname(visit_numbers[readings$VISIT]),
  VSSEQ = readings$VSSEQ,
  VSSPID = readings$VSSPID,
  VSSTRESN = readings$VSSTRESN
)

write.csv(advs_trace, "data/adam/advs_trace.csv",
          row.names = FALSE, na = "")

print(advs_trace[advs_trace$USUBJID == "SBP-101-015" &
                   advs_trace$AVISITN %in% c(0L, 12L), ])
