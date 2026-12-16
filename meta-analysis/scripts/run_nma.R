#!/usr/bin/env Rscript
# Frequentist network meta-analysis with metafor (contrast-based, multi-arm trials handled).
# Usage: Rscript run_nma.R --data arms.csv --ref placebo --out nma_out [--small_values good|bad]
# Arm-level data, one row per arm: study, treatment, n, mean, sd   (continuous outcome, mean difference)
#   or: study, treatment, n, events --measure OR                    (binary outcome, log odds ratio)
suppressPackageStartupMessages({library(metafor); library(jsonlite)})
args <- commandArgs(trailingOnly = TRUE)
opt <- list(measure = "MD", small_values = "good", out = "nma_out")
for (i in seq(1, length(args), 2)) opt[[sub("^--", "", args[i])]] <- args[i + 1]
d <- read.csv(opt$data, stringsAsFactors = FALSE); dir.create(opt$out, showWarnings = FALSE)
trts <- sort(unique(d$treatment)); if (is.null(opt$ref)) opt$ref <- trts[1]
if (!opt$ref %in% trts) stop("reference treatment not in data")
trts <- c(opt$ref, setdiff(trts, opt$ref))
# contrasts of each arm against the first arm of its study; shared-arm covariance for multi-arm trials
rows <- list(); Vb <- list()
for (s in unique(d$study)) {
  a <- d[d$study == s, ]; if (nrow(a) < 2) next
  a <- a[order(match(a$treatment, trts)), ]; b <- a[1, ]; o <- a[-1, , drop = FALSE]
  if (opt$measure == "MD") {
    yi <- o$mean - b$mean; vb <- b$sd^2 / b$n; vo <- o$sd^2 / o$n
  } else {
    lo <- function(e, n) log((e + .5) / (n - e + .5)); vl <- function(e, n) 1 / (e + .5) + 1 / (n - e + .5)
    yi <- lo(o$events, o$n) - lo(b$events, b$n); vb <- vl(b$events, b$n); vo <- vl(o$events, o$n)
  }
  rows[[s]] <- data.frame(study = s, base = b$treatment, trt = o$treatment, yi = yi,
                          design = paste(sort(a$treatment), collapse = ":"))
  m <- matrix(vb, nrow(o), nrow(o)); diag(m) <- vb + vo; Vb[[s]] <- m
}
dc <- do.call(rbind, rows); V <- bldiag(Vb[names(rows)])
X <- sapply(trts[-1], function(t) (dc$trt == t) - (dc$base == t)); colnames(X) <- trts[-1]
dc$comp <- paste(dc$trt, dc$base, sep = "-vs-")
fit <- rma.mv(dc$yi, V, mods = X, intercept = FALSE, random = ~ comp | study, rho = 1/2,
              struct = "CS", data = dc, method = "REML")
k_studies <- length(rows); k_trt <- length(trts)
# connectedness: every treatment estimable relative to reference
est <- setNames(c(0, coef(fit)), trts); vc <- matrix(0, k_trt, k_trt, dimnames = list(trts, trts)); vc[-1, -1] <- vcov(fit)
league <- outer(trts, trts, Vectorize(function(i, j) {
  e <- est[i] - est[j]; se <- sqrt(vc[i, i] + vc[j, j] - 2 * vc[i, j])
  if (i == j) "" else sprintf("%.2f (%.2f, %.2f)", e, e - 1.96 * se, e + 1.96 * se) }))
dimnames(league) <- list(trts, trts)
# P-scores (Rücker & Schwarzer, 2015): mean certainty that a treatment is better than each other one
sgn <- if (opt$small_values == "good") -1 else 1
pscore <- sapply(trts, function(i) mean(sapply(setdiff(trts, i), function(j) {
  se <- sqrt(vc[i, i] + vc[j, j] - 2 * vc[i, j]); pnorm(sgn * (est[i] - est[j]) / se) })))
# global inconsistency: add a design-level random effect and compare by likelihood ratio
fit_inc <- try(rma.mv(dc$yi, V, mods = X, intercept = FALSE, random = list(~ comp | study, ~ comp | design),
                      rho = 1/2, phi = 1/2, struct = c("CS", "CS"), data = dc, method = "REML"), silent = TRUE)
inc <- if (inherits(fit_inc, "try-error")) "not estimable" else {
  lr <- 2 * (logLik(fit_inc) - logLik(fit)); list(tau2_inconsistency = fit_inc$gamma2, LR = as.numeric(lr),
  p = as.numeric(pchisq(lr, 1, lower.tail = FALSE) / 2 + pchisq(lr, 0, lower.tail = FALSE) / 2)) }
res <- list(measure = opt$measure, reference = opt$ref, k_studies = k_studies, k_treatments = k_trt,
  k_contrasts = nrow(dc), multi_arm_studies = sum(sapply(Vb, nrow) > 1), tau2 = fit$tau2,
  vs_reference = lapply(setNames(trts[-1], trts[-1]), function(t) { i <- which(colnames(X) == t)
    list(est = unname(coef(fit)[i]), ci_low = fit$ci.lb[i], ci_high = fit$ci.ub[i], p = fit$pval[i]) }),
  p_scores = as.list(round(sort(pscore, decreasing = TRUE), 3)), inconsistency = inc,
  note = "P-scores rank treatments but ignore effect size and certainty; report the league table and CINeMA ratings beside them.")
write.csv(league, file.path(opt$out, "league_table.csv"))
write_json(res, file.path(opt$out, "nma_results.json"), auto_unbox = TRUE, pretty = TRUE, digits = 5)
png(file.path(opt$out, "forest_vs_reference.png"), width = 1600, height = 200 + 110 * (k_trt - 1), res = 220)
forest(coef(fit), sei = sqrt(diag(vcov(fit))), slab = trts[-1], xlab = paste("Effect vs", opt$ref), header = c("Treatment", "Estimate [95% CI]")); dev.off()
cat(toJSON(res[c("k_studies", "k_treatments", "tau2", "p_scores", "inconsistency")], auto_unbox = TRUE, pretty = TRUE, digits = 3), "\n")
