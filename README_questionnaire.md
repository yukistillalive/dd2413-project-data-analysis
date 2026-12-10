# Questionnaire analysis — Yakun

This component analyses the project questionnaire independently of the conversation
statistics. The existing `main_analysis.Rmd` is left unchanged: it currently contains
Lab 2 examples/placeholders and is not the final project analysis.

## Run locally

1. Open `dd2413-project-data-analysis.Rproj` in RStudio.
2. Obtain the team's data through the agreed private sharing channel and place copies at:
   - `data/questionnaire.csv`
   - `data/depth.csv`
3. Use **R 4.6.0 or later**. Exact Wilcoxon tests with ties require the newer R
   implementation; do not silently substitute asymptotic tests on an older version.
4. If packages are missing, install them once:

   ```r
   install.packages(c("rmarkdown", "knitr", "dplyr", "tidyr", "ggplot2"))
   ```

5. Open `questionnaire_analysis.Rmd` and click **Knit**, or run:

   ```r
   source("render_questionnaire.R")
   ```

The HTML report is saved beside the Rmd. `outputs/` contains PNG plots.
`data/derived/` contains scored data, descriptive tables, test results, a missing-item
sensitivity table, ID audit, source checksums and a local open-response review file.
Re-running overwrites these derived outputs; it does not overwrite the two input CSVs.
RStudio's Knit uses a fresh session. The standalone render script also defines all
analysis objects from the two input files; no manually prepared Console objects are needed.

## Design and scoring

- One questionnaire per participant; normal/Golem conditions come from the unique
  participant mapping in `depth.csv`, not from questionnaire row order.
- Appointment blocks were fixed: normal first, Golem later. This was not random
  assignment. Results are exploratory group associations, with a time/order limitation.
- Sincere = mean(truthful, genuine, sincere, frank).
- Benevolent = mean(benevolent, kind, considerate, has goodwill).
- MDMT responses: 0–7; Does Not Fit is missing. Available-item means and valid-item
  counts are retained. The sensitivity table additionally requires 3/4 valid items.
- I1 is the focal intrusiveness item. I2 and I3 are separate exploratory items.
- Sincere, Benevolent and I1 receive exact two-sided rank tests and one Holm correction
  across those three tests. This is a post-collection update to the earlier proposal,
  not a preregistered plan. Mystical perception is a separate diagnostic comparison.
- Cliff's delta and mean differences are Golem minus normal. Rank tests do not
  establish causal effects or automatically test differences in medians.
- ID variants O4/O5/O8 are explicitly corrected, with the original ID retained in
  `data/derived/id_mapping.csv`. Confirm these against the session log at team review.

The report links the official MDMT guide and R statistical documentation. No
conversation-text analysis, inter-rater reliability or disclosure-depth statistics
are claimed as part of this questionnaire component.

## Integrate into the group R Markdown

The simplest route is to copy the questionnaire report body into the master file
after the team removes the old Lab 2 examples. Do not copy its YAML header. Keep the
`q_`-prefixed chunk labels, objects and setup chunk to avoid collisions. All paths
are relative to the repository root. The report's section order is: data/scoring,
background, descriptive plots, manipulation check, trust/intrusiveness, sensitivity.
The team can then place its conversation-statistics section afterwards.

If the team prefers a child document, copy the same body without YAML into
`sections/questionnaire.Rmd`, keep paths rooted at the project directory, and call it:

````r
```{r questionnaire_child, child='sections/questionnaire.Rmd'}
```
````

Do not include both the copied body and the child: each chunk should run only once.
If the master already sets global knitr options, retain one agreed setup style.
The `q_setup` chunk loads required packages, defines formatting helpers and checks R
version; retain those operations even when removing duplicated display options.

### Join to participant-level conversation summaries

`data/derived/questionnaire_scored.csv` has one row per `participant` and includes:

| Columns | Meaning |
| --- | --- |
| `participant`, `condition` | Join key Pxx; condition normal/golem |
| `sincere_score`, `benevolent_score` | Available-item dimension means, 0–7 |
| `sincere_n`, `benevolent_n` | Valid item counts, 0–4 |
| `intrusion_1`, `intrusion_2`, `intrusion_3` | Separate 1–7 ratings |
| `mystical` | Manipulation-check rating, 1–7 |
| `english`, `myth_familiarity` | 1–7 self-report ratings |
| Remaining background columns | Gender, age group, robot experience and AI use |

Once the teammate creates `conversation_summary` with **one row per participant**:

```r
questionnaire_summary <- read.csv("data/derived/questionnaire_scored.csv")
stopifnot(!anyDuplicated(questionnaire_summary$participant),
          !anyDuplicated(conversation_summary$participant),
          setequal(questionnaire_summary$participant, conversation_summary$participant))

# If the conversation summary contains condition, verify it before joining.
if ("condition" %in% names(conversation_summary)) {
  condition_check <- merge(questionnaire_summary[c("participant", "condition")],
                           conversation_summary[c("participant", "condition")],
                           by = "participant")
  stopifnot(all(condition_check$condition.x == condition_check$condition.y))
  conversation_summary$condition <- NULL
}
combined_summary <- dplyr::left_join(questionnaire_summary, conversation_summary,
                                    by = "participant")
```

Never treat repeated questionnaire scores joined onto conversation turns as
independent participants. Whether word count/depth should be averaged across
questions, first answers or all follow-ups belongs to the conversation analysis
protocol; this component does not choose that definition for the teammate.

## GitHub handoff

This repository is public. Commit the Rmd, render script, this README and ignore
rules. Keep input data, individual scores, open responses and rendered local reports
out of the public repository. They are covered by `.gitignore`.

After local review, publish the `yakun-questionnaire` branch and open a pull request
into `main`. Review the actual diff; do not force-add ignored files. Team members
need their own private copies of the input CSVs to reproduce the report.

## Working analysis checkpoints

- Confirm the ID corrections and condition labels against the session log.
- Agree that the final Methods describe the actual eight-item instrument and
  three-test correction family, rather than the earlier 12-item plan.
- Read the local open-response review file; the keyword count is descriptive,
  not a completed qualitative coding study.
- Retain the fixed time-block limitation and missing-item sensitivity result when
  interpreting the findings.
