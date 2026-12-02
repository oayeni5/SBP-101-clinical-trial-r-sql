# Read the saved Week 12 results
results <- read.csv("outputs/week12_primary_results.csv")
estimate <- results$adjusted_difference_mmhg
lower <- results$lower_95_mmhg
upper <- results$upper_95_mmhg

# Save the plot as an image
png("outputs/week12_treatment_effect.png", width = 1200, height = 500, res = 150)
par(mar = c(6, 3, 3, 2))

plot(
  estimate, 1,
  type = "n",
  xlim = range(lower, upper, 0) + c(-1, 1),
  ylim = c(0.7, 1.3),
  yaxt = "n",
  bty = "n",
  xlab = "Adjusted difference in change from baseline (mmHg)",
  ylab = "",
  main = "Week 12 Systolic Blood Pressure",
  sub = "Study Drug A minus placebo | Synthetic trial"
)

abline(v = 0, lty = 2, col = "gray50")
segments(lower, 1, upper, 1, lwd = 3, col = "#176B87")
points(estimate, 1, pch = 19, cex = 1.6, col = "#176B87")
text(estimate, 1.13, sprintf("%.2f (95%% CI %.2f to %.2f)", estimate, lower, upper))

dev.off()
