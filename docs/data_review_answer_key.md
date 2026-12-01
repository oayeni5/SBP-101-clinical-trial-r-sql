# SBP-101 data review answer key

Try the raw data checks before reading this page.

| Check | Expected finding |
|---|---|
| Repeated blood pressure key | Participant `048`, Week 8, reading `2`. Both rows have source ID `BP0816` and match in every column. Keeping one copy reduces the working data from 1,191 to 1,190 rows. |
| Blank Week 12 systolic value | Participant `015`, reading `2`, source ID `BP0990`. There are two Week 12 rows but only one usable systolic value. The Week 12 average stays missing. |
| No Week 12 blood pressure rows | Participants `033`, `043`, `078`, `089`, and `118`. Participants `033` and `089` withdrew consent. The other three were recorded as completing the study, with no explanation for the missing readings in the reviewed files. |
| Dose dates out of order | Participant `064`. The recorded last dose date is `2025-01-09` and the recorded first dose date is `2025-01-10`. The end date stays blank in EX while the discrepancy is unresolved. |

The Week 12 model includes 114 of the 120 randomized participants.
SQL and R agree for all 120 participants on the endpoint and model inclusion.

See the [issue log](SBP-101_issue_log.md) for the follow-up questions and
handling decisions.
