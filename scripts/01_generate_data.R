# SBP-101. Fictional educational data, generated entirely in base R.
# Run from the project folder with source("scripts/01_generate_data.R").
# This script writes the original synthetic extracts and contains exercise spoilers.

set.seed(1012026, kind = "Mersenne-Twister", normal.kind = "Inversion",
         sample.kind = "Rejection")

raw_dir <- "data/raw"
dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)

n <- 120
id <- sprintf("%03d", seq_len(n))
site <- rep(c("01", "02", "03"), each = 40)
day1 <- as.Date("2025-01-06") + sample(0:41, n, replace = TRUE)
drug <- "Study Drug A"
placebo <- "Placebo"

# Randomize 20 to each group within each site. Keep the teaching case in Drug A.
assigned <- unlist(lapply(unique(site), function(x) {
  sample(rep(c(drug, placebo), each = 20))
}), use.names = FALSE)
if (assigned[15] != drug) {
  swap_index <- which(site == site[15] & assigned == drug)[1]
  assigned[swap_index] <- placebo
  assigned[15] <- drug
}

demographics <- data.frame(
  participant_id = id, site_id = site,
  age_years = sample(30:75, n, replace = TRUE),
  sex = sample(c("Female", "Male"), n, replace = TRUE),
  race = sample(c("Asian", "Black or African American", "White",
                  "More than one race", "Not reported"), n, replace = TRUE,
                prob = c(.15, .24, .43, .14, .04))
)
randomization <- data.frame(
  participant_id = id, randomization_date = day1,
  randomization_time = "08:45", assigned_treatment = assigned
)

# Include untreated participants, early discontinuations, and a dispensing error.
never_dosed <- c(27, 91)
stopped_early <- c(15, 33, 64, 89, 110)
withdrew <- c(33, 89)
missed_final <- c(43, 78, 118)
actual <- assigned
dispensing_error <- which(assigned == drug &
                            !seq_len(n) %in% c(15, never_dosed, stopped_early))[1]
actual[dispensing_error] <- placebo
actual[never_dosed] <- NA_character_
last_dose_day <- rep(83L, n)
last_dose_day[stopped_early] <- 55L
last_dose_day[never_dosed] <- NA_integer_
delayed_visit <- 83L + sample(-3:3, n, replace = TRUE)
delayed_visit[15] <- 84L
dosed <- which(!is.na(actual))
exposure <- data.frame(
  participant_id = id[dosed], actual_treatment = actual[dosed],
  first_dose_date = day1[dosed], first_dose_time = "09:00",
  last_dose_date = day1[dosed] + last_dose_day[dosed],
  route = "Oral", frequency = "Once daily",
  doses_taken = last_dose_day[dosed] + 1L -
    sample(0:4, length(dosed), replace = TRUE)
)
# The source date below will require review.
exposure$last_dose_date[exposure$participant_id == "064"] <- day1[64] - 1L

treatment_status <- rep("Completed", n)
treatment_reason <- rep(NA_character_, n)
treatment_status[never_dosed] <- "Not started"
treatment_reason[never_dosed] <- "Participant decision"
treatment_status[stopped_early] <- "Discontinued"
treatment_reason[stopped_early] <- c("Adverse event", "Withdrawal of consent",
                                    "Participant decision", "Withdrawal of consent",
                                    "Participant decision")
study_status <- rep("Completed", n)
study_reason <- rep(NA_character_, n)
study_status[withdrew] <- "Discontinued"
study_reason[withdrew] <- "Withdrawal of consent"
disposition <- rbind(
  data.frame(participant_id = id, milestone = "Study treatment",
             status = treatment_status, reason = treatment_reason,
             status_date = day1 + ifelse(is.na(last_dose_day), 0, last_dose_day)),
  data.frame(participant_id = id, milestone = "Study participation",
             status = study_status, reason = study_reason,
             status_date = day1 + ifelse(seq_len(n) %in% withdrew, 56,
                                         pmax(delayed_visit, 84L)))
)

# Keep each clinic reading as its own row, with its original source record ID.
visit_names <- c("Screening", "Day 1", "Week 4", "Week 8", "Week 12")
base_sbp <- rnorm(n, 151, 8)
base_dbp <- rnorm(n, 91, 6)
response <- rnorm(n, 0, 5)
treated <- !is.na(actual) & actual == drug
visit_data <- lapply(seq_along(visit_names), function(v) {
  subjects <- if (v == 5L) setdiff(seq_len(n), c(withdrew, missed_final)) else seq_len(n)
  i <- rep(subjects, each = 2L)
  reading <- rep(1:2, times = length(subjects))
  offset <- switch(v, -7L, 0L, 27L, 55L, delayed_visit[i])
  active_effect <- ifelse(treated[i], 1, 0)
  if (v == 5L) active_effect[i %in% stopped_early] <- 0.4 * active_effect[i %in% stopped_early]
  sbp_change <- c(1, 0, -2, -3, -4)[v] - c(0, 0, 3, 5, 6)[v] * active_effect
  dbp_change <- sbp_change / 2
  data.frame(
    participant_id = id[i], visit = visit_names[v], reading_no = reading,
    measurement_date = day1[i] + offset,
    measurement_time = ifelse(reading == 1, "08:30", "08:32"),
    position = "Seated", unit = "mmHg",
    systolic_bp = round(base_sbp[i] + sbp_change + (v >= 3L) * response[i] +
                          rnorm(length(i), 0, 3)),
    diastolic_bp = round(base_dbp[i] + dbp_change + rnorm(length(i), 0, 2))
  )
})
blood_pressure <- do.call(rbind, visit_data)
blood_pressure$source_record_id <- sprintf("BP%04d", seq_len(nrow(blood_pressure)))
blood_pressure$systolic_bp[blood_pressure$participant_id == "015" &
                             blood_pressure$visit == "Day 1"] <- c(152, 148)
bp15_final <- blood_pressure$participant_id == "015" & blood_pressure$visit == "Week 12"
blood_pressure$systolic_bp[bp15_final] <- c(140, NA)
duplicate_row <- with(blood_pressure, participant_id == "048" &
                        visit == "Week 8" & reading_no == 2)
blood_pressure <- rbind(blood_pressure, blood_pressure[duplicate_row, ])

# Retain verbatim adverse event terms. Each row represents one reported event.
event_pool <- setdiff(seq_len(n), c(15, withdrew, never_dosed))
event_person <- c(sample(event_pool, 42, replace = TRUE), 15, 27)
event_n <- length(event_person)
event_day <- c(sample(0:50, event_n - 2, replace = TRUE), 54L, -2L)
event_start <- day1[event_person] + event_day
adverse_events <- data.frame(
  participant_id = id[event_person],
  event_id = sprintf("AE%03d", seq_len(event_n)),
  reported_term = c(sample(c("Headache", "Dizziness", "Nausea", "Fatigue",
                             "Upper respiratory infection"),
                           event_n - 2, replace = TRUE), "Dizziness", "Headache"),
  onset_date = event_start,
  end_date = event_start + sample(1:7, event_n, replace = TRUE),
  severity = sample(c("Mild", "Moderate"), event_n, replace = TRUE, prob = c(.8, .2)),
  serious = "No"
)

tables <- list(demographics = demographics, randomization = randomization,
               exposure = exposure, blood_pressure = blood_pressure,
               adverse_events = adverse_events, disposition = disposition)
for (name in names(tables)) {
  write.csv(tables[[name]], file.path(raw_dir, paste0(name, ".csv")),
            na = "", row.names = FALSE)
}
