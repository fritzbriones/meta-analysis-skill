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
- Loignon et al. (2026, JAP): journal checklist, data and code on OSF, author contact with response counts, coder calibration, bare-bones analysis; cross-lagged MASEM with time lag as a moderator (see special-designs.md C1).
- Busso, Park & Irazoque (2023, IDB working paper): 44 studies, 68 programmes, 431 estimates on business training; content categories that a new review should map onto.

## Believability check before writing the conclusion (Lee et al., 2026)
Lee, Kaul, Krumholz, Pocock, Lam & Zannad (2026, Lancet 408(10560), 1143-1146, https://doi.org/10.1016/S0140-6736(26)01087-1) judge a meta-analysis on whether three things line up. Use it as a structured guide, not a score. Their ten-point appraisal checklist (paper's appendix p 4) covers: (1) protocol and transparency; (2) study design; (3) methodological rigour; (4) data richness; (5) effect size and clinical interpretability; (6) dose-response gradient; (7) statistical precision; (8) heterogeneity; (9) publication bias; (10) direction of residual bias. The first step is always whether pooling would be valid and helpful, that is, whether the studies are aligned enough in population, endpoints and design. (Domain names from the paper's first page; the appendix wording was not read.) Map each domain to where the review reports it, and say "not assessable" rather than guessing.
- **Evidence:** are the included studies rigorous, complete, trustworthy and relevant to the question? Beyond risk of bias, check selective reporting, retractions and data-integrity problems, including possibly fabricated trials (see "Common errors and retractions" below).
- **Methods:** registered in advance, done openly, analysed in a way that fits the data (models-and-tests.md).
- **Inference:** does the pooled result make clinical or practical sense, given the populations, interventions, comparators and outcomes that were combined?
Points to apply:
- Ask first whether the studies should be pooled at all; a review without a summary estimate is sometimes the right result ("When not to pool", models-and-tests.md).
- More studies do not mean stronger evidence: pooling mismatched populations, treatments, comparators or outcomes gives false precision.
- I-squared measures statistical heterogeneity, not credibility; low I-squared does not make clinically different studies comparable.
- Individual-participant-data meta-analysis is not automatically better than a well-designed study-level one.
- An early meta-analysis of a safety signal can be useful for prompting further work and still be overinterpreted; word such results as signals. Their example, the 2007 rosiglitazone meta-analysis, pooled short trials in heterogeneous populations that were not designed for cardiovascular outcomes, at trial level, without handling zero-event trials and without sensitivity analyses; a dedicated outcomes trial later gave a fuller picture. Checks: were the trials designed and long enough for the outcome, how were zero-event trials handled (methods that drop them or add arbitrary continuity corrections change the answer), and which sensitivity analyses were run.
- **Meta-analysis is not a pooled analysis:** a meta-analysis combines study-level estimates with fixed-, random-effects or Bayesian models that weight studies and allow for between-study heterogeneity; a pooled analysis merges participant-level data from several trials into one dataset analysed as a single population. Say which one was done; a single pooled estimate across trials whose patients differ in severity, background therapy or endpoint patterns needs its own justification. The two are complementary, not interchangeable.
- Influence and visibility (citations, guideline use) are not evidence of a meta-analysis's clinical value.
- A body's grading rule (e.g., a guideline's "level A" criteria) is that body's framework, not a general statistical standard; name the framework when citing it.

## Common errors and why meta-analyses get retracted
- Retractions of meta-analyses for methodological flaws have been increasing, especially after 2015, while retractions for ethical violations have been decreasing (Chen et al., 2021, Syst Rev 10, 267, https://doi.org/10.1186/s13643-021-01822-2).
- The most frequent statistical error is the SE/SD mix-up: putting a standard error where a standard deviation belongs, which inflates SMDs. Among the 20 most highly cited meta-analyses in strength and conditioning research, 85% contained statistical errors and 45% had at least one effect size computed with an SE instead of an SD; 60% of SMDs above 3 came from this mix-up (Kadlec, Sainani & Nimphius, 2023, Sports Med 53(2), https://doi.org/10.1007/s40279-022-01766-0). The same mix-up led to the retraction of two meta-analyses on blood pressure and supplements in the Journal of Human Hypertension (Retraction Watch, 2019).
- The other recurring errors in that study: outliers not checked; correlated effects from one study treated as independent; effects not weighted by their variance; within-group change reported instead of the between-group difference. Multi-arm trials counted twice (shared control) and subgroup analyses that were not needed or were over-interpreted are also common (Cochrane guidance on common statistical errors).
- Retracted primary studies inside meta-analyses: in 3,902 meta-analyses that included retracted trials, removing those trials changed the direction of the pooled effect in 8.4% and its statistical significance in 16.0%, with larger impact when a meta-analysis had fewer studies (Xu et al., 2025, BMJ 389, e082068, https://doi.org/10.1136/bmj-2024-082068).
- An overview that pooled each meta-analysis as one study, instead of pooling the RCTs, was retracted for that reason (PLOS ONE retraction, 2019, mindfulness-based interventions overview).
**Before submitting:** recheck the three largest and the three most heavily weighted effect sizes against the source tables; screen every SMD above 3; confirm no SE was used as an SD; confirm no sample or control group is counted twice; check every included report's retraction status (Crossref retraction relation through `verify_reference`, the Retraction Watch database, the publisher page).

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
14. Any SMD above 3? Check whether an SE was used as an SD.
15. Are within-group pre-post changes pooled as if they were treatment effects?
16. Does any included study have a retraction or expression of concern?
17. Do several included papers analyse the same cohort or survey, and is the "combined sample" a sum that counts people more than once?
18. Are adjusted and unadjusted estimates pooled together without coding which is which?
19. Were correlations corrected for unreliability with default values, and are uncorrected results reported?
20. Is a significant small-study test reported but left out of the discussion or the conclusions?
21. Does a prescriptive conclusion ("should be prioritised", "likely to yield the greatest benefits") rest mostly on cross-sectional associations, without a certainty rating?

Audit example: Teychenne et al. (2026, Br J Sports Med 60(4), 267-285, https://doi.org/10.1136/bjsports-2025-109806), domain-specific physical activity and mental health, an update of a 2017 review (372 studies, 361 meta-analysed, 1,160 effects). Strengths: PROSPERO registration; methods replicating the earlier review, which makes the update comparable; five databases, including a backfill of the one the first review missed; duplicate screening; a three-level model with effects nested in studies; separate models for mental health and mental ill health; design, risk of bias, sex and age as moderators; the 10 studies that could not be pooled reported narratively. Issues to check: about 72% of studies are cross-sectional (count given as "n=2661", likely 266) yet the conclusion says leisure-time activity should be prioritised in guidelines and interventions; no GRADE or other certainty rating; I-squared described only in bands, with no tau or prediction intervals; no robust variance estimation; Egger's test significant for mental health (z = 36.3) but not discussed, and fail-safe N calculated; correlations corrected with a default reliability of .70 for single items and missing values, while device measures were set to 1.0; conversions from odds ratios and betas, and the handling of adjusted vs unadjusted estimates, not described; the 3,323,711 combined sample is a sum of study samples with overlap between cohorts addressed for only one pair of papers; work-related activity "positively associated with mental ill health" from observational studies where occupation and socioeconomic position are obvious confounders; risk of bias scored as a summed 0-6 score (mean 3.28), with double coding of 10% (kappa 0.77).

Audit example (abstract only; check the full text): Lee, Yuan, Boland, Chang, Jairath & Singh (2026, Clin Gastroenterol Hepatol 24(4), 923-931, https://doi.org/10.1016/j.cgh.2025.07.009), 14 RCTs, 3,139 patients with moderate-to-severe Crohn's disease, remission by disease location for advanced therapies vs placebo. Checks: whether colonic vs ileal efficacy was compared within trials (ratio of ORs per trial, pooled) or by testing the difference between separately pooled subgroup ORs (P < .001 overall; P = .059 anti-interleukins; P < .001 JAK inhibitors); how many trials reported both locations; whether location subgroups were prespecified or stratified at randomization (likely post hoc); exclusion of ileocolonic disease, a common phenotype, limits who the advice applies to; odds ratios without absolute risk differences or placebo rates per location; "efficacy only in colonic disease" for JAK inhibitors rests on few trials (ileal OR 1.01, 95% CI 0.54 to 1.89); ICEMAN credibility of each claimed modification; no certainty rating mentioned in the abstract.
22. Are post hoc or secondary reports of an included trial counted as separate studies (the same patients twice)? Link every report to its parent trial ID.
23. Are maintenance trials with randomised withdrawal (responders re-randomised to drug or placebo) pooled with induction trials or interpreted as if all patients were treated from the start?
24. Is "no difference between agents" based on comparing separately pooled effects, without a formal comparison (interaction test or NMA) and with wide intervals?

Audit example (abstract only): Patel et al. (2026, Aliment Pharmacol Ther 63(4), 452-467, https://doi.org/10.1111/apt.70446), bowel urgency with advanced therapies for IBD, 29 RCTs plus 15 post hoc studies of RCTs, eight agents, binary absence of urgency, RRs. Checks: whether the 15 post hoc reports describe patients already counted in the 29 trials, and how each report was mapped to its parent trial; induction (RR 1.77) and maintenance (RR 2.40) analysed separately, which is right, but maintenance trials usually re-randomise responders, so the maintenance RR describes keeping a response, in a selected population; "no major differences between anti-IL-23 agents and upadacitinib" is a comparison of separate pooled RRs, not a test, so say "no evidence of a difference" with the interval; urgency was measured with different instruments and cut-offs (e.g., 0-10 rating scales vs diary items), so check the definition of "absence" per trial; inclusion was limited to studies reporting a binary outcome, and urgency is reported mainly in recent trials of newer agents, so outcome-reporting bias and missing data from older drug classes limit comparisons between classes; risk of bias and certainty ratings not mentioned in the abstract.

## Using AI and automation in the review
The evidence on automated meta-analysis supports AI as an assistant with human verification, not as a replacement:
- **Where the field is:** a PRISMA review of 61 studies of automated meta-analysis (Li, Mathrani & Susnjak, 2026, Res Synth Methods, https://doi.org/10.1017/rsm.2025.10065) found most work automates data processing (52.5%), few address later synthesis stages (16.4%), and only one study tried full-process automation; heterogeneity assessment and bias evaluation remain largely manual.
- **Data extraction accuracy:** in a benchmark of three LLMs on 58 RCTs (Li, Mathrani & Susnjak, 2026, Res Synth Methods, https://doi.org/10.1017/rsm.2025.10066) precision was high but recall low; most errors (87.8%) were missing fields, and recall for statistical results was 0.21 to 0.76. Domain-specific prompts helped most. Their guidance: study characteristics can be largely automated with light review; risk of bias can be pre-filled with human judgement; statistical results need mandatory human verification.
Rules for this skill: AI and scripts (e.g., `extract_stats.py`) find candidate values; a human checks every effect size against the page before it enters the sheet; AI is never counted as a coder or rater; report which tools were used, for which steps, and how outputs were checked.

