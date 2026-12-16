# Network meta-analysis (NMA)

Part of the meta-analysis skill. Use when trials compare different interventions with each other and with control (e.g., training vs mentoring vs grants vs control), so that interventions never compared head to head can be compared through common comparators (Salanti, 2012, Res Synth Methods 3(2), https://doi.org/10.1002/jrsm.1037).

## When an NMA is justified
1. **Transitivity:** trials comparing different pairs must be similar enough in effect modifiers (population, firm size, setting, outcome timing) that each treatment could in principle have been in any trial. Tabulate effect modifiers by comparison before analysis.
2. **Connected network:** every treatment links to the others through at least one path; draw the network graph (nodes sized by number of participants, edges by number of trials).
3. **Clear nodes:** define each treatment node precisely (a "business training" node that mixes 2-day and 6-month programmes violates transitivity); register node definitions.
4. **Enough trials:** with few trials per edge, results are fragile; report how many trials inform each comparison directly.

## Running it
`scripts/run_nma.R` fits a frequentist contrast-based NMA in metafor (random effects with common heterogeneity across comparisons, rho = 1/2 so multi-arm trials are handled correctly):
```
Rscript run_nma.R --data arms.csv --ref control --small_values good|bad --out nma_out
```
Input: one row per arm (study, treatment, n, mean, sd; or study, treatment, n, events with `--measure OR`). Output: effects versus the reference with 95% CIs, a league table (cell = row treatment minus column treatment), P-scores, a design-level inconsistency variance with a likelihood-ratio test (approximate global check), and a forest plot. Tested on Senn et al.'s diabetes network (`metadat::dat.senn2013`, 26 trials, 10 treatments; examples/senn2013_arms.csv): tau-squared 0.10 by REML, metformin versus placebo -1.13 (95% CI -1.42 to -0.84).
If the netmeta package is available, cross-check with `netmeta()` and use `netsplit()` for node-splitting (direct versus indirect evidence per comparison; Dias et al., 2010, Stat Med 29(7-8), https://doi.org/10.1002/sim.3767) and `decomp.design()` for the design-by-treatment test. Graph-theory background: Rücker (2012), Res Synth Methods 3(4), https://doi.org/10.1002/jrsm.1058.

## Star networks and node definitions
- **Star network:** if every trial compares an active treatment with the same control (placebo-only trials), every comparison between active treatments is purely indirect, and inconsistency cannot be tested (there is no direct evidence to compare with). Say so in the abstract, keep the CINeMA rating for indirectness and incoherence explicit, and do not describe one active treatment as "worse than" another without that caveat.
- **Dose as part of the node:** pooling all doses of a drug (or all lengths of a training programme) into one node mixes different interventions; define nodes by dose or intensity, or test dose in sensitivity.
- **Direction wording:** write every network comparison as "A versus B" with the ratio for that order; an RR of 0.35 reported for "mazdutide had greater risk than retatrutide" is retatrutide versus mazdutide, which readers can misread.
- Audit example (abstract-level only): Akram et al. (2026, Diabetes Obes Metab, https://doi.org/10.1111/dom.71608), 19 placebo-controlled RCTs of five GLP-1-based multi-agonists: a star network with no head-to-head trials (acknowledged), so active-versus-active nausea and diarrhoea differences are indirect only; check whether doses were pooled within each drug, how inconsistency was handled, CINeMA ratings per comparison, and that each active-versus-active ratio is labelled with its direction. Compare a design that defines nodes by dose and titration (Yin et al., 2026, medRxiv preprint, https://doi.org/10.64898/2026.11.13.26367524).

## Inconsistency
- Inconsistency means direct and indirect evidence disagree. Check globally (design-by-treatment interaction) and locally (node-splitting for each comparison with both direct and indirect evidence).
- A non-significant global test is weak reassurance when the network is sparse; report local splits.
- If inconsistency is found, look for effect modifiers (transitivity failure) before reporting pooled network estimates.

## Ranking
- P-scores (frequentist analogue of SUCRA; Rücker & Schwarzer, 2015, BMC Med Res Methodol 15, 58, https://doi.org/10.1186/s12874-015-0060-8) say how certain we are that a treatment is better than the average competitor; they ignore the size of differences and the certainty of evidence.
- Never report rankings alone: give the league table and the certainty of each comparison beside them; a top rank based on one small trial is not a recommendation.

## Certainty and reporting
- Rate confidence in each comparison with CINeMA (within-study bias, reporting bias, indirectness, imprecision, heterogeneity, incoherence; Nikolakopoulou et al., 2020, PLOS Med 17(4), e1003082, https://doi.org/10.1371/journal.pmed.1003082).
- Report with PRISMA-NMA (Hutton et al., 2015, Ann Intern Med 162(11), https://doi.org/10.7326/M14-2385): network graph, effect-modifier table by comparison, league table, inconsistency checks, rankings with caveats, CINeMA table.
- Multi-arm trials: enter all arms; never split them into independent two-arm comparisons (that double-counts the shared arm).

## Causal meta-analysis: a caution for ratio measures
Berenfeld et al. (2025, arXiv:2505.20168, "Causal Meta-Analysis: Rethinking the Foundations of Evidence-Based Medicine"; check the published version) show that classical fixed- and random-effects estimators have a clear causal interpretation for risk differences, but for risk and odds ratios the pooled value need not equal the effect in any defined target population, and they propose arm-based causal aggregation. Practical rule: state the target population of the pooled effect; for binary outcomes, report the risk difference beside RR or OR; for ratio-of-means effects (e.g., profits), say that the pooled ratio is an average across trials, not the effect for a named population, and where arm-level means are in comparable units, check the conclusion with an arm-based estimate.

## Audit example: Sinopoulou et al. (2026, Inflamm Bowel Dis 32(1), 53-66, https://doi.org/10.1093/ibd/izaf191)
Immunomodulators and advanced therapies for inducing remission in Crohn's disease: 79 RCTs, 20,724 participants, frequentist random-effects NMA (netmeta), risk ratios.
Strengths to copy: GRADE for NMA in two stages (direct and indirect evidence, then network imprecision and incoherence), rated in duplicate; absolute effects (risk difference, NNT) beside every RR; magnitude labels (small, moderate, large) from thresholds agreed in a Delphi survey of stakeholders rather than the authors' own judgement; a registered protocol; sensitivity analyses (concomitant thiopurine use, biologic-only trials, trials from 2003 onward); missing outcomes counted as treatment failures.
Checks for this kind of network:
- **Different time points in one node:** endpoints from 2 to 30 weeks were pooled, using each trial's primary endpoint. Remission depends on when it is measured, so this is a transitivity problem; prefer a time-window rule (e.g., 6 to 14 weeks for induction) or time as a node attribute, and report how many trials fall outside it.
- **Nodes defined by a trial-level proportion:** "combination therapy" meant more than 50% of participants on a thiopurine. A node built from a share of patients mixes monotherapy and combination; name the threshold in the node definition and show the result at other thresholds (the paper's 20% exclusion is one).
- **One baseline risk for all comparisons:** RD and NNT came from a single pooled placebo rate (189 per 1,000). Placebo rates differ by population (biologic-naive vs exposed) and era; give absolute effects for at least two baseline risks.
- **Inconsistency:** report a global test (design-by-treatment) and node-splitting, not only loop-specific checks; say how many comparisons rest on indirect evidence only.
- **Ranking:** SUCRA ranks are unstable when estimates are imprecise; report them with the RRs and certainty, not alone.
- **Tools:** risk of bias with RoB 1 rather than RoB 2; CINeMA as an alternative to GRADE-NMA for confidence ratings; comparison-adjusted funnel plots are hard to read with few trials per comparison.

## Audit example: Li, Li, Ma & Chen (2026, Front Immunol 17, 1706446, https://doi.org/10.3389/fimmu.2026.1706446)
First-line systemic therapy for advanced hepatocellular carcinoma, 24 RCTs (n = 13,572), 26 regimens, Bayesian fixed-effect NMA (gemtc), HRs for OS and PFS, SUCRA ranking, coherence by DIC, analyses stratified by HBV, HCV and non-viral cause; PROSPERO-registered, PRISMA-NMA. Checks (from the abstract; confirm in the full text):
- **Fixed effect in a star network:** most regimens connect to sorafenib (or lenvatinib) through one trial each, so tau cannot be estimated from the data and a fixed-effect model gives credible intervals that are too narrow. Fit a random-effects model with an informative prior on tau (e.g., empirical priors for the outcome type), report both, and say that rankings rest on single trials.
- **Coherence by DIC with few loops:** a DIC comparison between consistency and inconsistency models has little power when there are almost no closed loops; say how many loops exist and that coherence is largely untestable.
- **Etiology subgroups from trial subgroup HRs:** stratified NMAs pool each subgroup separately and then name "etiology-specific optima". This is the across-trial ("daft") comparison: etiology is entangled with trial region (HBV-dominant trials enrolled mostly in China or Asia) and with the drug. Estimate within-trial interactions (HR in HBV / HR in non-viral, per trial) and pool them (models-and-tests.md, "Subgroups reported inside trials"); rate credibility with ICEMAN; subgroup HRs are usually post hoc and unstratified.
- **"Only X was significant in subgroup Y"** compares significance across subgroups of very different size; non-significance in the small HCV and non-viral groups is mainly imprecision.
- **Hazard ratios under non-proportional hazards:** immunotherapy survival curves often cross or separate late, so one HR summarises poorly; check proportional hazards in each trial and, where curves are available, reconstruct individual data and compare restricted mean survival time.
- **Outcome definitions:** ORR by RECIST 1.1 vs mRECIST, and PFS by investigator vs blinded central review, differ across open-label trials; harmonise or stratify. Indirect ORR ratios against sorafenib (e.g., RR 8.00) can be very large and unstable.
- **Redundancy:** at least four other NMAs of first-line HCC therapy appeared between 2023 and 2026 (including one in the same journal four months later). Search for overlapping reviews first, state what is new, and compare results with theirs.

