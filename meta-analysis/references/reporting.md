# Certainty, reporting and auditing

Part of the meta-analysis skill.

## GRADE certainty for each outcome and category
Start at high for randomized trials (and for non-randomized studies assessed with ROBINS-I). Rate down one or two levels for:
1. Risk of bias: most weight from results at high risk (RoB 2) or serious or critical risk (ROBINS-I).
2. Inconsistency: wide prediction interval, effects in opposite directions, unexplained heterogeneity.
3. Indirectness: population, intervention or outcome differs from the question (e.g., owner-only practices when the question is about leading employees).
4. Imprecision: CI includes both a meaningful benefit and no effect or harm; few studies or events.
5. Publication bias: small-study effects, many unpublished registered trials, results only from working papers by one group.
Write a reason for every downgrade. Present a summary-of-findings table: outcome, k studies (k effects), pooled estimate with 95% CI, prediction interval, certainty, plain-language statement.

## What to report
**Text:** k studies and k effects per analysis; metric and conversion rules; model, rho, estimator; pooled estimate (and percent for log ratios) with 95% CI, df and p; prediction interval; tau-squared and I-squared by level; moderator estimates per level, the HTZ test (F, df, p) and the levels not tested; small-study tests or why not run; every sensitivity analysis.
**Tables:** study characteristics (design, country, sample, intervention, outcomes, follow-up, risk of bias); pooled results by category and outcome; summary of findings; deviations from protocol.
**Figures:** PRISMA 2020 flow (Page et al., 2021); forest plot (study-level averages, with the pooled estimate and PI); risk-of-bias traffic-light plot (robvis); funnel plot only if the test was run.
**Files:** data sheet with page references, the analysis script, results file and session information on OSF.

## Wording rules
- "The pooled estimate was ..." not "X increases Y by ..." unless the included designs are causal and the certainty is at least moderate.
- Non-significance is not evidence of no effect; say what the CI excludes.
- Report the PI in the same sentence as the average when the PI includes zero.
- A moderator difference is between studies, not within firms.
- If an earlier meta-analysis exists, compare estimates and explain differences (coverage, metric, model, dates).

## Exemplars
- Loignon et al. (2026, JAP): journal checklist, data and code on OSF, author contact with response counts, coder calibration, bare-bones analysis.
- Busso, Park & Irazoque (2023, IDB working paper): 44 studies, 68 programmes, 431 estimates on business training; content categories that a new review should map onto.

## Audit checklist for a published meta-analysis
1. Does k (studies and effects) match across abstract, text, tables, forest plot and PRISMA?
2. Was dependence handled (multilevel or RVE), or were several effects per study treated as independent?
3. Are metrics mixed in one model (correlations with d; TOT with ITT)?
4. Is a prediction interval reported? Is heterogeneity interpreted, not only tested?
5. Were moderator tests run on levels with one or two studies? Are df reported?
6. Were small-study tests run with fewer than 10 studies, or with a method that ignores dependence?
7. Are all registered analyses reported, and deviations explained?
8. Can three effect sizes be reproduced from the cited tables?
9. Do the conclusions use causal language the designs cannot support?
10. Are data and code shared?
11. Is fail-safe N the only publication-bias check? (It is not a valid one.)
12. For MASEM: two-stage or one-stage, k and N per cell, and are mediation claims limited to what was manipulated?
13. Were many moderators and interactions tested without correction or a pre-registered plan?
