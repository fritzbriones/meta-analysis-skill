# Extracting and converting effect sizes

Part of the meta-analysis skill. Record for every row: study_id, es_id, outcome, follow-up (months), arm, estimator (ITT/TOT), the raw numbers used, the formula, the page or table, and who extracted and who checked it.

## Choosing the metric
| Outcome as reported | Metric | Why |
|---|---|---|
| Profits, sales, revenue in currency levels, treatment and control means | Log ratio of means (ROM, lnRR): yi = ln(m1/m2), vi = sd1^2/(n1 m1^2) + sd2^2/(n2 m2^2) (Hedges et al., 1999) | Scale-free across currencies; back-transform as 100(exp(yi) - 1) percent |
| Regression coefficient on log outcome (ITT) | yi = coefficient, vi = SE^2 | Already a log ratio; exact for small effects, use 100(exp(b) - 1) for percent |
| Regression coefficient on level outcome with control mean | yi = ln(1 + b / control mean), vi approximately (SE / (control mean + b))^2 | Delta-method approximation; flag as converted |
| Continuous scale (practices index, self-efficacy) | Standardized mean difference with small-sample correction (Hedges' g) | Common in management outcomes |
| Binary (survival, adoption of a practice) | Log odds ratio, or log risk ratio | Choose one and keep it |
| Correlational designs | Fisher z of r | Only if correlational studies are in scope; never pooled with trial effects |

Never pool different metrics in one model. If a study reports only percentage effects, yi = ln(1 + pct/100), with the SE converted the same way.

## Does a study qualify for the meta-analysis?
A study enters a pooled analysis only if all of these hold; otherwise it stays in the review and the narrative synthesis, with the reason recorded:
1. **Same question:** population, intervention or exposure, comparison and outcome match the analysis (same construct, even if measured with different scales).
2. **Compatible design:** comparisons that estimate the same quantity (randomized trials with randomized trials; a sensitivity analysis adds quasi-experiments). Correlational and experimental results are not pooled together.
3. **Between-group contrast:** treatment versus control, not only a pre-post change within the treated group.
4. **Independent or modelled dependence:** each sample counted once per analysis; several effects from one sample are modelled (multilevel or RVE), never treated as independent.
5. **Enough statistics:** a mean difference with SDs, a test statistic (t, F with 1 df, chi-square with 1 df, z), an exact p-value, a CI, an odds ratio, a regression coefficient with SE, or r; otherwise contact the authors.
6. **Same direction coding:** every effect coded so that a positive value means the same thing (e.g., benefit); reverse scales and outcomes where lower is better are flipped and logged.
7. **Not retracted and not flagged:** check retraction and expression-of-concern status for every included report before analysis and again before submission.
8. **Enough studies in the category:** the pre-registered minimum (e.g., five); below it, synthesize narratively.

## Cohen's d and Hedges' g
For two independent groups, d = (M1 - M2) / SD_pooled, with SD_pooled = sqrt(((n1-1)SD1^2 + (n2-1)SD2^2) / (n1 + n2 - 2)); its variance is v = (n1 + n2)/(n1 n2) + d^2 / (2(n1 + n2)). Hedges' g corrects small-sample bias: g = J d with J = 1 - 3/(4(n1 + n2) - 9), and v_g = J^2 v. Report g. Conversions (implemented and self-tested in `scripts/es_convert.R`; `metafor::escalc` covers most of them too):
| Reported | Conversion to d |
|---|---|
| Independent-samples t | d = t sqrt(1/n1 + 1/n2) |
| F with 1 numerator df | t = sqrt(F), sign taken from the means, then as for t |
| Point-biserial r | d = 2r / sqrt(1 - r^2) (roughly equal groups); back: r = d / sqrt(d^2 + (n1+n2)^2/(n1 n2)) |
| Odds ratio | d = ln(OR) sqrt(3) / pi (logit method; Chinn, 2000, Stat Med 19(22), https://doi.org/10.1002/1097-0258(20001130)19:22<3127::AID-SIM784>3.0.CO;2-M) |
| 2x2 chi-square (df = 1) | r = sqrt(chi-square / N), sign from the data, then as for r |
| Exact p with group sizes | t from p and df, then as for t (flag as approximate) |
| SE of each group mean | SD = SE sqrt(n) first; never put an SE where an SD belongs |
Pre-post (repeated-measures) designs: use the between-group difference in change scores, or the post-test difference adjusted for baseline, standardized by the pooled baseline (or post-test) SD; the variance needs the pre-post correlation, so state the value used and test alternatives. Do not standardize by the SD of change scores (d_z) and pool it with independent-groups d.
Plausibility: an SMD above about 3 in social or behavioural research is a red flag; check it against the paper before using it.

## Getting the variance
In order of preference: reported SE of the estimate; CI (SE = (upper - lower) / (2 x 1.96), on the log scale for ratios); t or z statistic (SE = b / t); exact p-value (z from p, then SE = b / z; flag as approximate); SDs and ns. If none is available, contact the authors (one reminder after two weeks). Do not impute an SE from "p < .05" alone; keep the study in narrative synthesis and say so.

## SD or SE? Sample size or replicates?
- **Screen the whole sheet for SE/SD mix-ups:** reported SDs should not depend on sample size, whereas SEs shrink as 1/sqrt(n). Regress log(SD) on log(n) across studies (`check_sd_vs_n()` in `scripts/es_convert.R`); a slope near -0.5 means many "SDs" are SEs. Then check flagged rows against the papers (Mikolajewicz & Komarova, 2019, Front Physiol 10, 203, https://doi.org/10.3389/fphys.2019.00203).
- **When a paper does not say whether it reports SD or SE:** record it as unclear, try the methods section, figure legends and supplements, and contact the authors. If it stays unclear, treat the value as an SE (the conservative choice, since the implied SD is larger and the effect smaller), say so, and test the other choice in sensitivity.
- **n must count independent units:** technical replicates or repeated measurements of the same firm, person or sample are not independent observations; using them as n inflates precision. Take n as the number of independently randomized units (firms, owners, villages) and record the source.
- **If a range of n is reported,** extract the lowest value and flag it.
- **Data read from figures:** use a digitizer (e.g., WebPlotDigitizer or MetaLab), extract twice (or by two people) and record that the value came from a figure.

## Design problems to handle
- **Cluster randomization** (villages, markets, groups) without a cluster-robust SE: multiply the variance by the design effect 1 + (m - 1) ICC, with m the average cluster size and ICC from the study or a stated assumption; log the value and test it in sensitivity.
- **Multiple arms sharing one control:** keep one row per arm; the shared control creates dependence, handled by the multilevel model and robust variance estimation (do not split the control group by hand unless you also use RVE).
- **Several follow-ups or outcomes:** extract all; give each its own es_id in the same study_id; specify the default (e.g., longest follow-up) and a sensitivity analysis on the alternative.
- **Treatment-on-the-treated vs intention-to-treat:** default to ITT; TOT effects are larger when take-up is low and are not comparable.
- **Winsorized or trimmed profits:** record which; extract both when reported (planned sensitivity analysis).
- **Skewed outcomes and zeros:** log ratios need positive means; if the control mean is near zero, use SMD and say why.
- **Same trial in several reports:** one study_id; take each estimate from the most complete report; record all report IDs.

- **Same data in several papers:** large cohorts and surveys (national health surveys, biobanks) are analysed in many papers. Code a dataset or cohort ID, model it as a level above the paper (or keep one paper per dataset and outcome), and do not report the sum of study samples as the number of people; call it "combined sample, possibly overlapping".
- **Adjusted vs zero-order estimates:** do not pool partial correlations or betas from adjusted models with unadjusted r without coding which was used; analyse adjustment as a moderator and say which estimate the main model uses. Converted odds ratios and standardized betas need a stated formula (betas are not correlations).
- **Corrections for unreliability with default values:** a blanket reliability of .70 for single items inflates each r by about 1/sqrt(.70 x ryy); report corrected and uncorrected pooled estimates, the share of imputed reliabilities, and do not compare corrected effects across domains whose imputation rates differ.

## Coding quality
- Calibrate first: coders jointly code a few studies (e.g., five) in up to three rounds, revising the codebook each round.
- Double-extract a random 20% and report agreement (Krippendorff's alpha per field); re-check every effect size used in the synthesis against the source table.
- Recompute every converted effect size in the script from the raw numbers stored in the sheet; never type a computed yi by hand.
- Keep AI pre-fills in a separate column; humans enter final values.
