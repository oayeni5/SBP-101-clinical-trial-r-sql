# Keep the available visit averages.
advs <- read.csv("data/adam/advs.csv", na.strings = "")
plot_data <- subset(advs, ITTFL == "Y" & !is.na(AVAL))
groups <- c("Study Drug A", "Placebo")
plot_data$TRTP <- factor(plot_data$TRTP, levels = groups)

# Calculate the mean for each visit and group.
visit_means <- aggregate(AVAL ~ AVISITN + TRTP, data = plot_data, FUN = mean)
means <- xtabs(AVAL ~ AVISITN + TRTP, data = visit_means)
visits <- as.numeric(rownames(means))
colors <- c("#176B87", "#A14626")

# Save the figure.
dir.create("outputs", showWarnings = FALSE)
png("outputs/mean_systolic_bp_by_visit.png",
    width = 1200, height = 800, res = 150)
matplot(visits, means, type = "b", pch = c(16, 17),
        lty = 1, lwd = 2, col = colors, xaxt = "n",
        xlab = "Visit", ylab = "Mean systolic blood pressure (mmHg)",
        main = "Observed blood pressure by assigned treatment")
axis(1, at = c(0, 4, 8, 12),
     labels = c("Baseline", "Week 4", "Week 8", "Week 12"))
legend("topright", legend = groups, col = colors,
       pch = c(16, 17), lty = 1, lwd = 2, bty = "n")
dev.off()
