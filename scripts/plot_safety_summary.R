# Read the safety summary
safety <- read.csv("outputs/safety_summary.csv")
safety <- safety[rev(seq_len(nrow(safety))), ]

# Make the labels next to the bars
labels <- sprintf(
  "%.1f%% (%d of %d)",
  safety$percent,
  safety$with_at_least_one_event,
  safety$safety_n
)

# Save the chart
png("outputs/safety_adverse_events.png", width = 1200, height = 500, res = 150)
par(mar = c(5.5, 8, 4, 2))

bar_positions <- barplot(
  safety$percent,
  names.arg = safety$treatment_received,
  horiz = TRUE,
  las = 1,
  xlim = c(0, 100),
  col = "#176B87",
  border = NA,
  main = "Participants With at Least One Adverse Event",
  xlab = "Percent of participants in the safety analysis"
)

text(safety$percent + 2, bar_positions, labels, adj = 0)
mtext("Grouped by treatment received | Synthetic trial", side = 1, line = 4)

dev.off()
