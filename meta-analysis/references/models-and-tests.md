# Models, heterogeneity, moderators, small-study effects and sensitivity

Part of the meta-analysis skill. `scripts/run_meta.R` implements the defaults below.

## Default model: correlated-and-hierarchical effects with RVE
- Random effects at two levels: between studies and between effect sizes within studies (`rma.mv(yi, V, random = ~ 1 | study_id/es_id)`).
- Sampling covariance within studies approximated with an assumed correlation rho (default 0.6) via `vcalc()`; report rho and test 0.5 and 0.8 in sensitivity (Pustejovsky & Tipton, 2022).
- Inference with cluster-robust CR2 standard errors and Satterthwaite degrees of freedom (`clubSandwich::coef_test`), so results stay valid if the working model is wrong (Hedges et al., 2010; Tipton, 2015).
- If Satterthwaite df < 4, the p-value is unreliable; report the estimate descriptively (Tipton, 2015).
- One effect per study (no dependence): `rma(yi, vi, method = "REML")`, with Knapp-Hartung adjustment.

## Heterogeneity
- Report tau-squared at each level and I-squared by level (share of total variance; Higgins & Thompson, 2002, generalised to three levels).
- Always report the 95% prediction interval beside the CI: the CI says where the average is; the PI says where the effect of a new comparable study is likely to fall (IntHout et al., 2016). A PI that includes zero or harm changes the practical message even when the average is positive.
- Report tau as well as tau-squared: tau is in the units of the effect size (log ratio, SMD), so it can be read directly (e.g., true effects typically vary by about one tau around the mean), and the prediction interval is built from it. Tau-squared has no universal small/large cut-offs and depends on the metric.
- I-squared is a proportion, not an amount: with large, precise studies I-squared can be high even when tau is small, and with small studies I-squared can be low while tau is large. Interpret I-squared together with tau and the prediction interval, and do not choose fixed versus random effects from I-squared.
- Q tests alone are not a measure of heterogeneity size. A paper that reports only Q (no tau-squared, I-squared or prediction interval) has not shown how much effects vary.

- **Few studies:** with fewer than about 10 studies, I-squared is biased and its CI is wide (von Hippel, 2015, BMC Med Res Methodol 15, 35, https://doi.org/10.1186/s12874-015-0024-z) and the Q test has little power; report tau with its CI and the prediction interval, and do not read "I-squared = 0" as "no heterogeneity".
- **The CI is not where study results should fall.** A 95% CI covers the average effect; the range in which most study-level effects (or a new study) should fall is the prediction interval. A check that asks whether 95% of study results fall inside the pooled CI (the "coverage" check in some guides) confuses the two.
- **Influence diagnostics:** Baujat plot, leave-one-out, Cook's distance. Use them to find studies to examine, not to delete until the data look homogeneous; removing studies "until homogeneity" (cumulative exclusion) is exploratory only.

## Moderators
- Pre-registered moderators only; exploratory ones labelled as such.
- Category moderator: fit without intercept (one estimate per level) and test equality of levels with the HTZ Wald test (`Wald_test(..., test = "HTZ")`; Tipton & Pustejovsky, 2015).
- Only levels meeting the pooling threshold enter the test; thinner levels are reported narratively. With one or two studies per level the test is meaningless (the script enforces this).
- Continuous moderators: report the slope with CR2 SE and df; centre the variable.
- A moderator difference is an association between study features, not a causal effect of the feature: say so.
- **Within-study versus between-study relationships:** a slope across studies (meta-regression) can differ from, or even reverse, the slope within studies (aggregation or ecological bias). Where studies report outcomes at several levels of the moderator (several doses, programme lengths or follow-ups), estimate the within-study slope, pool it, and compare its sign and size with the meta-regression slope; agreement strengthens the claim (Mikolajewicz & Komarova, 2019).
- **Clustering studies to find groups** (e.g., k-means) always produces groups; treat any pattern found this way as a hypothesis, not a finding.
- With covariates (e.g., hours of training, firm size), report the category test with and without them.

## Small-study effects and selective reporting
- Run only with at least 10 studies in the analysis (studies, not effect sizes).
- Egger-type test adapted for dependent effects: add the standard error as a moderator in the multilevel model and test it with CR2 (Rodgers & Pustejovsky, 2021). A significant slope means small studies show larger effects; publication bias is one explanation among several (heterogeneity, design differences).
- PET-PEESE (Stanley & Doucouliagos, 2014) as sensitivity: PET intercept (SE as moderator); if it is significant, report the PEESE intercept (variance as moderator).
- Funnel plot of study-level averages for display; do not read asymmetry by eye alone.
- Do not use Rosenthal's fail-safe N: it assumes the missing studies average zero, ignores heterogeneity and says nothing about the size of any bias; Cochrane advises against it. Use the tests above and the design checks below.
- Egger's classic test assumes one independent effect per study; with several effects per study use the RVE version above.
- Add design checks that do not need a model: published versus working papers, registered versus unregistered trials, registered trials without reported results.

## Sensitivity analyses (report all that were planned)
- Alternative rho (0.5, 0.8); leave-one-study-out (range of estimates); excluding high risk of bias; ITT only; tier 1 (randomized) only; alternative follow-up; alternative metric (SMD); excluding converted or approximate effect sizes; published only versus working papers.
- Influence diagnostics (Viechtbauer & Cheung, 2010): Cook's distance and hat values; never delete an outlier silently.
- Report which sensitivity analyses change the conclusion, and say so in the Discussion.

## Binary outcomes (2x2 counts)
`scripts/binary_meta.R` follows the workflow of Balduzzi, Rücker & Schwarzer (2019), who use the `meta` and `metasens` packages; the script uses metafor so it runs here.
- **Fixed effect:** Mantel-Haenszel, which uses single-zero studies without a continuity correction. **Random effects:** Paule-Mandel tau-squared (recommended for binary outcomes) with Hartung-Knapp CIs, and a prediction interval. Report both and say which is primary.
- **Zero events:** count single-zero and double-zero studies. Adding 0.5 to every cell biases odds ratios; prefer Mantel-Haenszel or a binomial-normal GLMM (`rma.glmm`) and show the conclusion does not depend on the choice. Double-zero studies carry no information about the OR or RR but do about the risk difference.
- **Report the risk difference** (or absolute risks) beside a ratio, and the baseline risk it applies to.
- **Missing outcome data:** main analysis on available cases; then scenarios: missing participants had no event (ICA-0), all missing in one arm had the event, all in the other arm, and informative missingness odds ratios (IMOR, e.g., 0.5 and 2). The script's scenario variances treat imputed counts as observed; for the Higgins-White-Wood IMOR variance use `meta::metamiss`. If results change across plausible scenarios, say so in the conclusions. A subgroup difference between trials with and without dropouts is a warning sign that dropout relates to outcome.
- **Small-study effects** (10 or more studies): contour-enhanced funnel plot first, to judge whether missing studies sit in non-significant regions; for odds ratios use a test that does not depend on the SE-OR correlation (Harbord score test in `meta::metabias`, or Peters' test, `regtest(predictor = "ninv")`). Trim-and-fill and limit meta-analysis estimates are sensitivity analyses; asymmetry can come from clinical heterogeneity, so do not report the adjusted estimate as the true effect.
- **Influence and robustness** (Harrer et al., 2021, ch. 5.4): leave-one-out and Baujat plots (`plots.R`), and for small k a GOSH plot (`gosh()` in metafor) to see whether a subset of studies drives heterogeneity; removing outliers is a sensitivity analysis, never the main model.

## Subgroups reported inside trials (patient-level effect modifiers)
When trials report results separately for patient subgroups (disease location, sex, baseline severity), the question is effect modification within trials.
- **Compare within trials, then pool:** for each trial reporting both subgroups, compute the difference in log effects (ratio of ORs), with variance equal to the sum of the two variances, and pool these interactions (`within_trial_interaction()` in `binary_meta.R`). Pooling each subgroup separately and testing the difference between the two pooled estimates mixes true modification with between-trial differences (drug, dose, era, placebo response) and can create or hide an interaction (Fisher, Carpenter, Morris, Freeman & Tierney, 2017, BMJ, https://doi.org/10.1136/bmj.j573). Report both, with the within-trial estimate as primary, and state how many trials contribute to it.
- **Credibility:** rate each claimed modification with ICEMAN (Schandelmaier et al., 2020, CMAJ 192(32), E901-E906, https://doi.org/10.1503/cmaj.200077): within-trial vs between-trial comparison, chance (interaction test, not two separate p-values), prespecification with a stated direction, few subgroup claims, a continuous variable not cut into arbitrary groups, and consistency across related outcomes.
- **Subgroup data are usually post hoc and incomplete:** check whether trials stratified randomization by the subgroup, how many trials report it, and whether trials that report it differ from those that do not (selective reporting of subgroups).
- **Excluded middle categories:** dropping the largest group (e.g., mixed or ileocolonic disease) narrows who the result applies to; say so in the conclusion.
- **Ratio vs absolute:** a larger odds ratio in one subgroup may come from a lower placebo rate; report absolute risk differences per subgroup before advising treatment choice.
- **One class, few trials:** a "no effect in subgroup B" for a drug class with two or three trials is imprecision until shown otherwise; give the CI and the number of trials, and avoid "only in" wording.

## When not to pool
- Fewer studies than the threshold; incompatible metrics; designs that do not estimate the same quantity (e.g., correlational and experimental); extreme heterogeneity with no plausible common effect. Then synthesize narratively with the SWiM items (vote counting by direction only, with an effect direction plot) and say why pooling was not done.
