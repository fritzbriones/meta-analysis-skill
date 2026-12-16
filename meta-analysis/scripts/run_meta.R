#!/usr/bin/env Rscript
# Multilevel random-effects meta-analysis with robust variance estimation (CR2).
# Usage:
#   Rscript run_meta.R --data effects.csv --out results_dir [--measure yi|ROM|SMD]
#                      [--moderator category] [--min_k 5] [--min_k_bias 10] [--rho 0.6]
# Data: one row per effect size. Required: study_id, es_id and either
#   yi, vi  (already computed), or
#   m1, sd1, n1, m2, sd2, n2  (treatment, control) with --measure ROM (log ratio of means) or SMD.
# Optional columns: any moderator, rob (low/some/high), itt (1/0), published (1/0).
suppressPackageStartupMessages({library(metafor); library(clubSandwich); library(jsonlite)})
args <- commandArgs(trailingOnly = TRUE)
opt <- list(measure="yi", moderator=NA, min_k=5, min_k_bias=10, rho=0.6, out="meta_out")
for (i in seq(1, length(args), 2)) opt[[sub("^--","",args[i])]] <- args[i+1]
if (is.null(opt$data)) stop("--data is required")
opt$min_k <- as.numeric(opt$min_k); opt$min_k_bias <- as.numeric(opt$min_k_bias); opt$rho <- as.numeric(opt$rho)
dir.create(opt$out, showWarnings = FALSE, recursive = TRUE)
d <- read.csv(opt$data, stringsAsFactors = FALSE)
for (col in c("study_id","es_id")) if (!col %in% names(d)) stop("missing column: ", col)
if (opt$measure %in% c("ROM","SMD")) {
  need <- c("m1","sd1","n1","m2","sd2","n2"); miss <- setdiff(need, names(d))
  if (length(miss)) stop("missing columns for ", opt$measure, ": ", paste(miss, collapse=", "))
  d <- escalc(measure = opt$measure, m1i=m1, sd1i=sd1, n1i=n1, m2i=m2, sd2i=sd2, n2i=n2, data = d)
}
if (!all(c("yi","vi") %in% names(d))) stop("need yi and vi, or raw columns with --measure ROM/SMD")
d <- d[is.finite(d$yi) & is.finite(d$vi) & d$vi > 0, ]
k_es <- nrow(d); k_st <- length(unique(d$study_id))
res <- list(measure=opt$measure, k_effects=k_es, k_studies=k_st, rho_assumed=opt$rho)
if (k_st < opt$min_k) {
  res$status <- sprintf("Not pooled: %d studies, fewer than the pre-specified %d. Synthesize narratively.", k_st, opt$min_k)
  write_json(res, file.path(opt$out,"results.json"), auto_unbox=TRUE, pretty=TRUE); cat(res$status,"\n"); quit(save="no")
}
# Working model: correlated-and-hierarchical effects (Pustejovsky & Tipton, 2022)
V <- vcalc(vi, cluster = study_id, obs = es_id, data = d, rho = opt$rho)
fit_mv <- function(dat, Vm, mods = NULL) {
  if (is.null(mods)) rma.mv(yi, Vm, random = ~ 1 | study_id/es_id, data = dat, method = "REML", sparse = TRUE)
  else rma.mv(yi, Vm, mods = mods, random = ~ 1 | study_id/es_id, data = dat, method = "REML", sparse = TRUE)
}
m0 <- fit_mv(d, V)
rv <- coef_test(m0, vcov = "CR2", cluster = d$study_id)
ci <- conf_int(m0, vcov = "CR2", cluster = d$study_id)
pr <- predict(m0)
# multilevel I2 (Cheung, 2014 style): share of total variance by level
W <- solve(V); X <- model.matrix(m0); P <- W - W %*% X %*% solve(t(X) %*% W %*% X) %*% t(X) %*% W
typ <- (m0$k - m0$p) / sum(diag(P))
I2 <- 100 * m0$sigma2 / (sum(m0$sigma2) + typ)
res$overall <- list(estimate = unname(coef(m0)[1]), se_CR2 = rv$SE[1], df_satt = rv$df_Satt[1], p_CR2 = rv$p_Satt[1],
  ci_low = ci$CI_L[1], ci_high = ci$CI_U[1], pi_low = pr$pi.lb, pi_high = pr$pi.ub,
  tau2_between = m0$sigma2[1], tau2_within = m0$sigma2[2], I2_between = I2[1], I2_within = I2[2])
if (opt$measure == "ROM") res$overall$percent_change <- 100 * (exp(c(est = res$overall$estimate, lo = res$overall$ci_low, hi = res$overall$ci_high)) - 1)
if (any(rv$df_Satt < 4)) res$warning_df <- "Satterthwaite df < 4: CR2 p-values are unreliable; interpret with caution (Tipton, 2015)."
# moderator: only levels with at least min_k studies enter the pooled estimates and the equality test
if (!is.na(opt$moderator)) {
  mod <- opt$moderator; if (!mod %in% names(d)) stop("moderator not found: ", mod)
  counts <- tapply(d$study_id, d[[mod]], function(s) length(unique(s)))
  keep_lv <- names(counts)[counts >= opt$min_k]
  res$moderator <- list(name = mod, studies_per_level = as.list(counts), levels_tested = keep_lv,
    levels_narrative = setdiff(names(counts), keep_lv),
    note = sprintf("Only levels with at least %d studies are pooled and tested; the others are synthesized narratively. Null hypothesis: equal effects across tested levels.", opt$min_k))
  if (length(keep_lv) >= 1) {
    dm <- d[d[[mod]] %in% keep_lv, ]; dm[[mod]] <- factor(dm[[mod]])
    Vm <- vcalc(vi, cluster = study_id, obs = es_id, data = dm, rho = opt$rho)
    m1 <- fit_mv(dm, Vm, mods = as.formula(paste("~ 0 +", mod)))
    per <- coef_test(m1, vcov = "CR2", cluster = dm$study_id)
    res$moderator$estimates <- setNames(as.list(per$beta), levels(dm[[mod]]))
    res$moderator$se <- per$SE; res$moderator$df <- per$df_Satt; res$moderator$p <- per$p_Satt
    if (length(keep_lv) >= 2) {
      wt <- Wald_test(m1, constraints = constrain_equal(seq_along(keep_lv)), vcov = "CR2", cluster = dm$study_id, test = "HTZ")
      res$moderator$equality_test <- list(F = wt$Fstat, df_num = wt$df_num, df_denom = wt$df_denom, p = wt$p_val)
      if (wt$df_denom < 4) res$moderator$warning <- "Denominator df < 4: the HTZ test is unreliable (Tipton & Pustejovsky, 2015); report descriptively."
    } else res$moderator$equality_test <- "Not run: fewer than two levels meet the threshold."
  }
}
# small-study effects (only if enough studies)
if (k_st >= opt$min_k_bias) {
  d$sei <- sqrt(d$vi)
  eg <- fit_mv(d, V, mods = ~ sei); egt <- coef_test(eg, vcov = "CR2", cluster = d$study_id)
  pp <- fit_mv(d, V, mods = ~ vi);  ppt <- coef_test(pp, vcov = "CR2", cluster = d$study_id)
  res$small_study <- list(egger_rve_slope = egt$beta[2], egger_rve_p = egt$p_Satt[2],
    pet_intercept = egt$beta[1], pet_p = egt$p_Satt[1], peese_intercept = ppt$beta[1],
    note = "Egger-type test with RVE (Rodgers & Pustejovsky, 2021). PET-PEESE as sensitivity only (Stanley & Doucouliagos, 2014).")
  png(file.path(opt$out, "funnel.png"), width = 1600, height = 1300, res = 220)
  funnel(rma(yi, vi, data = d), xlab = "Effect size", main = ""); dev.off()
} else res$small_study <- sprintf("Not run: %d studies, fewer than %d.", k_st, opt$min_k_bias)
# sensitivity
sens <- list()
for (r in c(0.5, 0.8)) { Vr <- vcalc(vi, cluster = study_id, obs = es_id, data = d, rho = r); sens[[paste0("rho_", r)]] <- unname(coef(fit_mv(d, Vr))[1]) }
loo <- sapply(unique(d$study_id), function(s) { dd <- d[d$study_id != s, ]; if (length(unique(dd$study_id)) < 2) return(NA)
  Vs <- vcalc(vi, cluster = study_id, obs = es_id, data = dd, rho = opt$rho); unname(coef(fit_mv(dd, Vs))[1]) })
sens$leave_one_study_out <- list(min = min(loo, na.rm = TRUE), max = max(loo, na.rm = TRUE), by_study = as.list(setNames(loo, unique(d$study_id))))
sub_fit <- function(keep, label) { dd <- d[keep, ]; if (length(unique(dd$study_id)) < 2) return(sprintf("%s: too few studies", label))
  Vs <- vcalc(vi, cluster = study_id, obs = es_id, data = dd, rho = opt$rho); unname(coef(fit_mv(dd, Vs))[1]) }
if ("rob" %in% names(d)) sens$excluding_high_rob <- sub_fit(tolower(d$rob) != "high", "excluding high RoB")
if ("itt" %in% names(d)) sens$itt_only <- sub_fit(d$itt == 1, "ITT only")
if ("published" %in% names(d)) { sens$published_only <- sub_fit(d$published == 1, "published"); sens$working_papers_only <- sub_fit(d$published == 0, "working papers") }
res$sensitivity <- sens
# forest plot (study-level averages for readability)
agg <- aggregate(d, cluster = study_id, V = V, addk = TRUE)
fs <- rma(yi, vi, data = agg, slab = agg$study_id)
png(file.path(opt$out, "forest.png"), width = 1800, height = max(900, 120 * nrow(agg) + 400), res = 220)
forest(fs, xlab = "Effect size (study-level average)", header = c("Study", "Estimate [95% CI]")); dev.off()
res$status <- "Pooled"
res$reporting_reminder <- "Report k studies and k effects, CR2 estimate with 95% CI and df, prediction interval, tau2 and I2 by level, moderator test, small-study tests (if run) and every sensitivity analysis, including those that change conclusions."
write_json(res, file.path(opt$out, "results.json"), auto_unbox = TRUE, pretty = TRUE, digits = 6)
cat(toJSON(res$overall, auto_unbox = TRUE, pretty = TRUE, digits = 4), "\n")
