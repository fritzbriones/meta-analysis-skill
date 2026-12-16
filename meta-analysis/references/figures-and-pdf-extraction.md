# Figures and PDF data extraction

Part of the meta-analysis skill.

## A. Figures (`scripts/plots.R`)
```
Rscript plots.R --data effects.csv --measure yi|ROM|SMD --label "Log ratio of means (profits)" \
  [--moderator hours] [--rob rob.csv] [--arms arms.csv] [--backtransform exp] --out figs
```
Each figure is written as PNG (300 dpi) and PDF. Tested on the simulated example, the example risk-of-bias table and the Senn 2013 network.
| Figure | When | Notes |
|---|---|---|
| Forest plot with prediction interval | Always | Study-level averages (several effects per study combined with the working correlation), ordered by effect; diamond = pooled estimate and 95% CI, dashed line = prediction interval; k, tau and I-squared in the summary row. Use `--backtransform exp` to show ratios. The pooled numbers to report come from `run_meta.R` (multilevel, CR2), not from this display model. |
| Contour-enhanced funnel plot | Only with 10 or more studies | Shading shows significance regions: missing studies in non-significant regions suggest publication bias; asymmetry inside significant regions suggests other causes. |
| Baujat plot | 3 or more studies | Studies top-right both drive heterogeneity and move the pooled estimate: examine, do not delete. |
| Leave-one-out forest | 3 or more studies | Pooled estimate without each study, against the full estimate. |
| Bubble plot | Continuous moderator | Meta-regression line with CI and prediction band; bubble size = weight. Between-study association only. |
| Risk-of-bias traffic light and summary bar | Risk-of-bias table | robvis-style; accepts RoB 2 (low / some / high) and ROBINS-I (low / moderate / serious / critical) labels. |
| Network graph | Network meta-analysis | Node size = participants, edge width and label = number of trials. |
Figure rules: label the effect metric and direction on the axis ("> 0 favours treatment"); show the prediction interval; state k; never draw a funnel plot below 10 studies; use the same study labels as the tables; colour-blind-safe colours.

## B. Extracting data from PDFs (`scripts/extract_stats.py`)
```
python3 extract_stats.py paper1.pdf paper2.pdf --out extraction_candidates.csv --tables tables
```
Reads each page and lists candidate statistics with page numbers: t, F, chi-square, r, d or g, effect with 95% CI (OR, RR, HR, SMD, MD), coefficient with SE, M and SD, mean (SD) pairs, n, exact p and 95% CIs; flags words for SE versus SD, ITT versus TOT, cluster randomization and retraction or correction notices; saves detected tables as CSV; lists pages with figures. Tested on two published papers (an experiment reporting t, F, chi-square and OR with CI; an umbrella review reporting SMDs with CI).
Workflow:
1. Run it on the included PDFs (scanned PDFs need OCR first; the script reports when no text was found).
2. For each study, the extractor opens the candidate rows beside the PDF, chooses the values that answer the review question (right outcome, groups, time point, ITT), and enters them in the effect-size sheet with the page or table.
3. Values only in figures: digitize (WebPlotDigitizer), twice, and mark them as figure-derived.
4. Run `check_sd_vs_n()` and the plausibility checks (SMD above 3, SE/SD flags) on the sheet.
5. A second extractor checks a random 20% (and every effect used in the synthesis) against the PDFs; report agreement.
Limits: the script finds numbers, not meaning. It cannot tell which group is treatment, which outcome or time point is relevant, or whether a value is adjusted; it misses rotated tables, values split across lines and figure-only results. It is a search aid for the human extractor, its output is never entered without checking against the page, and it is never counted as a coder.
