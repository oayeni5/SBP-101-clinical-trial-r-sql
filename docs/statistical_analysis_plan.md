# SBP-101 practice statistical analysis plan

SBP-101 is a synthetic clinical trial for practice.

## Primary endpoint

The primary endpoint is change in mean seated systolic blood pressure
from Day 1 baseline to Week 12, in mmHg.

Average two available systolic readings at each visit. For participants
who received treatment, both Day 1 readings must be before the first dose.
For participants who never received treatment, use their scheduled Day 1
readings. Calculate change as the Week 12 average minus the baseline average.

## Efficacy analysis

Include all randomized participants in the efficacy population and group
them by assigned treatment. Use available Week 12 readings even if a
participant stopped study treatment early.

Fit an analysis of covariance model with Week 12 change as the outcome,
assigned treatment as the group, and baseline blood pressure as a
covariate. Report the adjusted difference as Study Drug A minus Placebo,
with a 95% confidence interval.

If either visit average is missing, leave change missing. The model uses
participants with both averages. Report the number assigned and the number
in the model for each group. This practice analysis uses no imputation.

## Safety summary

Include participants who received at least one dose and group them by the
treatment received. Count events that began from the first dose date
through the recorded end of study participation, including both dates.
Report the number and percentage of participants with at least one event.

## Outputs and checks

Produce a primary results table, a safety summary, a figure of observed
mean systolic blood pressure by visit, and a listing of missing Week 12
results. Compare the SQL and R endpoint values for each participant.
