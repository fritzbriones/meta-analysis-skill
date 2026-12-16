# meta-analysis skill

A Claude skill for planning, running, checking and reporting meta-analyses in systematic reviews (management, economics, social sciences): effect-size extraction and conversion, multilevel random-effects models with robust variance estimation (CR2), prediction intervals, moderator tests (HTZ), small-study tests for dependent effects, sensitivity analyses, GRADE and reporting.

- `meta-analysis/SKILL.md` - workflow
- `meta-analysis/references/` - effect sizes; models and tests; reporting, GRADE and audit checklist
- `meta-analysis/scripts/run_meta.R` - analysis script (R: metafor, clubSandwich, jsonlite)
- `meta-analysis/examples/` - simulated example data (not real trials)

Test: `cd meta-analysis/examples && Rscript make_example.R && Rscript ../scripts/run_meta.R --data example_effects.csv --measure ROM --moderator category --min_k 4 --out out`
