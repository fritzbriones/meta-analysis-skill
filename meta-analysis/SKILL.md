---
name: meta-analysis
description: Plan, run, check and report a meta-analysis (including network meta-analyses, prevalence meta-analyses and umbrella reviews) for a systematic review in management, economics or the social sciences - effect-size extraction and conversion, multilevel random-effects models with robust variance estimation for dependent effects, heterogeneity and prediction intervals, moderator tests, small-study tests, sensitivity analyses, GRADE certainty, and reporting tables and figures, in R with metafor and clubSandwich.
---

# Meta-analysis

Use when a systematic review pools quantitative results: planning a meta-analysis in a protocol, extracting and converting effect sizes, running the models, checking an assistant's extraction, writing the Results, or auditing someone else's meta-analysis.

Core principle: **the pooled number is only as good as the effect sizes and the rules fixed before seeing them.** Extract from the full text with a page for every value, fix the model and thresholds in the protocol, report every analysis that was run, and say plainly when a category is too thin to pool.

## How this skill is organised
| Phase | Read |
|---|---|
| 1 Plan (protocol) | this file |
| 2 Decide which studies qualify; extract and convert effect sizes (Cohen's d, Hedges' g, r, OR) | `references/effect-sizes.md`, `scripts/es_convert.R` |
| 3 Model, heterogeneity, moderators; binary outcomes (Mantel-Haenszel, Paule-Mandel, zero events, missing outcome data) | `references/models-and-tests.md`, `scripts/binary_meta.R` |
| 4 Small-study effects and sensitivity | `references/models-and-tests.md` |
| 5 Certainty (GRADE), common errors and retractions, reporting | `references/reporting.md` |
| Prevalence, umbrella review / meta-meta-analysis, or MASEM (incl. cross-lagged), psychometric (Hunter-Schmidt) and correlation-based meta-analysis, redundancy and relative weights | `references/special-designs.md`, `scripts/psychometric.R` |
| Network meta-analysis (several interventions compared through common comparators); causal meta-analysis caution for ratio measures | `references/network-meta-analysis.md`, `scripts/run_nma.R` |
| Figures (forest with prediction interval, contour funnel, Baujat, leave-one-out, bubble, risk-of-bias traffic light, network graph) and extracting candidate statistics from study PDFs | `references/figures-and-pdf-extraction.md`, `scripts/plots.R`, `scripts/extract_stats.py` |
| 6 Audit a published meta-analysis | `references/reporting.md`, section "Audit checklist", and `references/special-designs.md` |
Run the analysis with `scripts/run_meta.R` (tested on `examples/example_effects.csv`, simulated data).

## Phase 1: Plan before any effect size is extracted
Fix these in the protocol or registration (OSF, PROSPERO) and do not change them after seeing results; any later change is an amendment with a date and a reason:
1. **Question and the null hypothesis of each test.** If earlier reviews already pooled the average effect, the contribution is usually a moderator question; say the average effect is treated as established (e.g., Busso et al., 2023, for business training).
2. **Effect-size metric** for each outcome (log ratio of means for profits and sales reported in levels; standardized mean difference for scales; log odds ratio for binary outcomes; correlations only for correlational designs). One metric per analysis.
3. **Unit and dependence:** study (trial) is the cluster; several outcomes, follow-ups or arms per study are expected. Plan a multilevel model with robust variance estimation, not one effect per study chosen by hand.
4. **Pooling threshold:** minimum number of studies per category before pooling (often 5), and before small-study tests (10 studies, not 10 effect sizes).
5. **Moderators** with a reason for each; no fishing.
6. **Sensitivity analyses**, listed one by one.
7. **Smallest effect of interest** for interpretation (e.g., a 5% change in profits).
8. **Missing statistics:** author contact with one reminder; no imputation of effect sizes from p-values alone without saying so.
9. **Coder procedure:** calibration rounds, double extraction of a sample, re-checking of every effect size used in the synthesis.
10. **Subgroup rules and every technique you will use:** the exact criteria that place a study in a subgroup, each meta-regression variable, and each method from later phases (influence diagnostics, small-study tests, power), so later readers can see what was planned (Harrer et al., 2021, ch. 1.4.2). Post hoc analyses are labelled exploratory.
11. **Four classic objections, answered in the protocol** (Harrer et al., 2021, ch. 1.3): apples and oranges (how similar studies must be to pool, which follows from the question), garbage in, garbage out (risk of bias and how it enters the analysis), file drawer (grey literature, registries, small-study methods), researcher agenda (registration and conflicts of interest).
12. **Binary outcomes:** measure (OR, RR or RD), how zero-event and double-zero studies are handled, and how participants with missing outcomes are treated (available-case main analysis plus scenario analyses).

## Phase 2: Extract and convert
Read `references/effect-sizes.md`. Rules:
- Extract from the full text (tables, appendix, online supplement), never from the abstract. Record page or table for every number.
- Prefer intention-to-treat estimates; record treatment-on-the-treated separately.
- Record every eligible outcome and follow-up, including nulls and negative results, not only the headline.
- For cluster-randomized trials without a cluster-adjusted SE, apply the design effect and log it.
- AI may pre-fill only in a separate column; a human verifies every value. AI is never a coder in reliability statistics.

## Phase 3-4: Run the models
```
Rscript scripts/run_meta.R --data effects.csv --measure yi|ROM|SMD \
  --moderator category --min_k 5 --min_k_bias 10 --rho 0.6 --out results
```
Input: one row per effect size with `study_id`, `es_id` and either `yi`, `vi` or raw means, SDs and ns. Optional: `rob`, `itt`, `published` and moderators. Output: `results.json` (overall CR2 estimate, 95% CI, Satterthwaite df, prediction interval, tau-squared and I-squared by level, moderator estimates and HTZ test for levels meeting the threshold, Egger-type and PET-PEESE tests when there are enough studies, sensitivity analyses), `forest.png`, `funnel.png`.
The script refuses to pool below `--min_k` studies and keeps thin moderator levels out of the test; this is deliberate (a test on one or two studies gives meaningless F statistics).
Read `references/models-and-tests.md` for the choices behind the script and how to interpret warnings.

## Phase 5: Certainty and reporting
Read `references/reporting.md`: GRADE for each outcome and category, summary-of-findings table, what to report in text, tables and figures, and wording rules (prediction interval reported beside the CI; non-significance is not evidence of no effect; a pooled estimate is not a causal claim unless the included designs are causal).

## Checks before reporting
- Recount k studies and k effects from the data file; they match the text, tables and PRISMA flow.
- Every effect size in the synthesis traced to a page; a random 10-20% re-extracted against the papers.
- Every pre-registered analysis reported, including those that were not possible and why.
- Results file, tables and text give the same numbers (round once, from the file).
- Deviations from protocol listed in a table.

## Sources (DOIs verified on Crossref)
- Viechtbauer (2010), metafor, J Stat Softw 36(3), https://doi.org/10.18637/jss.v036.i03
- Hedges, Tipton & Johnson (2010), robust variance estimation, Res Synth Methods 1(1), https://doi.org/10.1002/jrsm.5
- Tipton (2015), small-sample RVE, Psychol Methods 20(3), https://doi.org/10.1037/met0000011
- Tipton & Pustejovsky (2015), HTZ tests of moderators, JEBS 40(6), https://doi.org/10.3102/1076998615606099
- Pustejovsky & Tipton (2022), working models for RVE, Prev Sci 23(3), https://doi.org/10.1007/s11121-021-01246-3
- Rodgers & Pustejovsky (2021), selective reporting tests with dependent effects, Psychol Methods 26(2), https://doi.org/10.1037/met0000300
- Stanley & Doucouliagos (2014), PET-PEESE, Res Synth Methods 5(1), https://doi.org/10.1002/jrsm.1095
- Hedges, Gurevitch & Curtis (1999), response ratios, Ecology 80(4), https://doi.org/10.1890/0012-9658(1999)080[1150:TMAORR]2.0.CO;2
- Higgins & Thompson (2002), I-squared, Stat Med 21(11), https://doi.org/10.1002/sim.1186
- IntHout et al. (2016), prediction intervals, BMJ Open 6(7), https://doi.org/10.1136/bmjopen-2015-010247
- Viechtbauer & Cheung (2010), outlier and influence diagnostics, Res Synth Methods 1(2), https://doi.org/10.1002/jrsm.11
- Page et al. (2021), PRISMA 2020, BMJ, https://doi.org/10.1136/bmj.n71
- Cheung & Chan (2005), two-stage MASEM, Psychol Methods 10(1), https://doi.org/10.1037/1082-989X.10.1.40
- Jak & Cheung (2020), one-stage MASEM, Psychol Methods 25(4), https://doi.org/10.1037/met0000245
- Hamaker, Kuiper & Grasman (2015), critique of the cross-lagged panel model, Psychol Methods 20(1), https://doi.org/10.1037/a0038889
- Dormann & Griffin (2015), optimal time lags in panel studies, Psychol Methods 20(4), https://doi.org/10.1037/met0000041
- Kuiper & Ryan (2018), time interval and cross-lagged conclusions, Struct Equ Modeling 25(5), https://doi.org/10.1080/10705511.2018.1431046
- Shaffer, DeGeest & Li (2016), discriminant validity of related constructs, Organ Res Methods 19(1), https://doi.org/10.1177/1094428115598239
- Tonidandel, LeBreton & Johnson (2009), significance of relative weights, Psychol Methods 14(4), https://doi.org/10.1037/a0017735
- Lee, Kaul, Krumholz, Pocock, Lam & Zannad (2026), what makes a meta-analysis believable, Lancet 408(10560), 1143-1146, https://doi.org/10.1016/S0140-6736(26)01087-1
- Balduzzi, Rücker & Schwarzer (2019), how to perform a meta-analysis with R, Evid Based Ment Health 22(4), 153-160, https://doi.org/10.1136/ebmental-2019-300117
- Fisher, Carpenter, Morris, Freeman & Tierney (2017), within-trial vs across-trial subgroup comparisons, BMJ j573, https://doi.org/10.1136/bmj.j573
- Schandelmaier et al. (2020), ICEMAN credibility of effect modification, CMAJ 192(32), https://doi.org/10.1503/cmaj.200077
- Sinopoulou et al. (2026), NMA audit example, Inflamm Bowel Dis 32(1), 53-66, https://doi.org/10.1093/ibd/izaf191
- Li, Li, Ma & Chen (2026), NMA audit example, Front Immunol 17, 1706446, https://doi.org/10.3389/fimmu.2026.1706446
- Li, Mathrani & Susnjak (2026), systematic review of automated meta-analysis, Res Synth Methods, https://doi.org/10.1017/rsm.2025.10065
- Li, Mathrani & Susnjak (2026), LLM data-extraction benchmark for meta-analysis, Res Synth Methods, https://doi.org/10.1017/rsm.2025.10066
- Patel et al. (2026), audit example, Aliment Pharmacol Ther 63(4), 452-467, https://doi.org/10.1111/apt.70446
- Harrer, Cuijpers, Furukawa & Ebert (2021), Doing Meta-Analysis with R: A Hands-On Guide, Chapman & Hall/CRC, https://doi.org/10.1201/9781003107347 (free online edition; the {dmetar} companion package)
- Chen et al. (2021), retractions of meta-analyses, Syst Rev 10, 267, https://doi.org/10.1186/s13643-021-01822-2
- Kadlec, Sainani & Nimphius (2023), common errors in meta-analyses, Sports Med 53(2), https://doi.org/10.1007/s40279-022-01766-0
- Xu et al. (2025), retracted trials in meta-analyses (VITALITY), BMJ 389, e082068, https://doi.org/10.1136/bmj-2024-082068
- Chinn (2000), odds ratio to d, Stat Med 19(22), https://doi.org/10.1002/1097-0258(20001130)19:22<3127::AID-SIM784>3.0.CO;2-M
- Salanti (2012), network meta-analysis, Res Synth Methods 3(2), https://doi.org/10.1002/jrsm.1037
- Rücker & Schwarzer (2015), P-scores, BMC Med Res Methodol 15, 58, https://doi.org/10.1186/s12874-015-0060-8
- Nikolakopoulou et al. (2020), CINeMA, PLOS Med 17(4), https://doi.org/10.1371/journal.pmed.1003082
- Hutton et al. (2015), PRISMA-NMA, Ann Intern Med 162(11), https://doi.org/10.7326/M14-2385
- Mikolajewicz & Komarova (2019), meta-analysis of basic research, Front Physiol 10, 203, https://doi.org/10.3389/fphys.2019.00203
- von Hippel (2015), I-squared bias in small meta-analyses, BMC Med Res Methodol 15, 35, https://doi.org/10.1186/s12874-015-0024-z
- Schwarzer et al. (2019), Freeman-Tukey back-transformation, Res Synth Methods 10(3), https://doi.org/10.1002/jrsm.1348
Cite only for what they say; check specific claims with the citation-claim-checker skill.
