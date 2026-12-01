# Read ADVS and keep the rows flagged for the model.
advs <- read.csv("data/adam/advs.csv", na.strings = "")
week12_model <- subset(advs, ANL01FL == "Y")
week12_model$TRTP <- factor(
  week12_model$TRTP,
  levels = c("Placebo", "Study Drug A")
)

# Compare Week 12 change while adjusting for baseline.
fit <- lm(CHG ~ TRTP + BASE, data = week12_model)
stopifnot(nobs(fit) == nrow(week12_model))

# Show the treatment difference and its 95% confidence interval.
term <- "TRTPStudy Drug A"
ci <- confint(fit, parm = term)

print(c(
  model_n = nobs(fit),
  difference = unname(coef(fit)[term]),
  lower_95 = ci[1, 1],
  upper_95 = ci[1, 2]
))

# Count assigned participants and participants in the model.
adsl <- read.csv("data/adam/adsl.csv", na.strings = "")
assigned_n <- table(adsl$TRT01P[adsl$ITTFL == "Y"])
model_n <- table(week12_model$TRTP)

# Save the Week 12 treatment comparison.
primary_results <- data.frame(
  comparison = "Study Drug A minus Placebo",
  drug_a_assigned = as.integer(assigned_n["Study Drug A"]),
  drug_a_in_model = as.integer(model_n["Study Drug A"]),
  placebo_assigned = as.integer(assigned_n["Placebo"]),
  placebo_in_model = as.integer(model_n["Placebo"]),
  adjusted_difference_mmhg = round(unname(coef(fit)[term]), 2),
  lower_95_mmhg = round(ci[1, 1], 2),
  upper_95_mmhg = round(ci[1, 2], 2)
)

dir.create("outputs", showWarnings = FALSE)
write.csv(primary_results, "outputs/week12_primary_results.csv",
          row.names = FALSE)
print(primary_results)
