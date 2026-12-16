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

## Getting the variance
In order of preference: reported SE of the estimate; CI (SE = (upper - lower) / (2 x 1.96), on the log scale for ratios); t or z statistic (SE = b / t); exact p-value (z from p, then SE = b / z; flag as approximate); SDs and ns. If none is available, contact the authors (one reminder after two weeks). Do not impute an SE from "p < .05" alone; keep the study in narrative synthesis and say so.

## Design problems to handle
- **Cluster randomization** (villages, markets, groups) without a cluster-robust SE: multiply the variance by the design effect 1 + (m - 1) ICC, with m the average cluster size and ICC from the study or a stated assumption; log the value and test it in sensitivity.
- **Multiple arms sharing one control:** keep one row per arm; the shared control creates dependence, handled by the multilevel model and robust variance estimation (do not split the control group by hand unless you also use RVE).
- **Several follow-ups or outcomes:** extract all; give each its own es_id in the same study_id; specify the default (e.g., longest follow-up) and a sensitivity analysis on the alternative.
- **Treatment-on-the-treated vs intention-to-treat:** default to ITT; TOT effects are larger when take-up is low and are not comparable.
- **Winsorized or trimmed profits:** record which; extract both when reported (planned sensitivity analysis).
- **Skewed outcomes and zeros:** log ratios need positive means; if the control mean is near zero, use SMD and say why.
- **Same trial in several reports:** one study_id; take each estimate from the most complete report; record all report IDs.

## Coding quality
- Calibrate first: coders jointly code a few studies (e.g., five) in up to three rounds, revising the codebook each round.
- Double-extract a random 20% and report agreement (Krippendorff's alpha per field); re-check every effect size used in the synthesis against the source table.
- Recompute every converted effect size in the script from the raw numbers stored in the sheet; never type a computed yi by hand.
- Keep AI pre-fills in a separate column; humans enter final values.
