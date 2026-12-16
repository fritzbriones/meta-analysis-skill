# Meta-analysis of a binary outcome (2x2 counts per study) with metafor, after the workflow of
# Balduzzi, Rücker & Schwarzer (2019, Evid Based Ment Health 22(4), 153-160), which uses the meta package.
# Usage: Rscript binary_meta.R data.csv [OR|RR|RD]
# CSV columns: study, ai (events, treatment), n1i (randomized, treatment), ci (events, control), n2i;
# optional: m1i, m2i (participants with missing outcome per arm), subgroup.
suppressMessages(library(metafor))

binary_meta <- function(d, measure = "RR") {
  res <- list()
  # 1. Fixed effect: Mantel-Haenszel, which keeps single-zero trials without a continuity correction
  res$mh <- rma.mh(ai = ai, n1i = n1i, ci = ci, n2i = n2i, data = d, measure = measure, add = 0, to = "none")
  # 2. Random effects: Paule-Mandel tau^2 (recommended for binary outcomes), Hartung-Knapp CIs, prediction interval
  es <- escalc(measure, ai = ai, n1i = n1i, ci = ci, n2i = n2i, data = d)        # adds 0.5 only to zero cells
  res$re <- rma(yi, vi, data = es, method = "PM", test = "knha")
  res$pred <- predict(res$re, transf = if (measure == "RD") NULL else exp)
  # 3. Zero events: count them, and check against a model that needs no correction (binomial-normal GLMM)
  res$zero <- c(single_zero = sum(xor(d$ai == 0, d$ci == 0)), double_zero = sum(d$ai == 0 & d$ci == 0))
  if (measure == "OR" && requireNamespace("lme4", quietly = TRUE))
    res$glmm <- tryCatch(rma.glmm(measure = "OR", ai = ai, n1i = n1i, ci = ci, n2i = n2i, data = d, model = "UM.FS"),
                         error = function(e) conditionMessage(e))
  # 4. Small-study effects: only with 10 or more studies
  if (nrow(d) >= 10) {
    res$egger <- regtest(res$re)                                  # Egger-type; for OR prefer the next line
    res$peters <- regtest(res$re, predictor = "ninv")             # Peters test (sample size), less biased for OR
    res$trimfill <- trimfill(rma(yi, vi, data = es, method = "PM"))
    res$limit_est <- res$egger$est                                # PET-type estimate as SE -> 0 ("limit")
  }
  # 5. Missing outcome data: scenario analyses (only if m1i/m2i are given)
  if (all(c("m1i", "m2i") %in% names(d))) res$missing <- missing_scenarios(d, measure)
  res
}

# Assumptions about participants with missing outcomes. Variances here treat imputed counts as observed, so
# they are too narrow; for the Higgins-White-Wood (2008) IMOR variance use meta::metamiss.
missing_scenarios <- function(d, measure = "RR", imor = c(0.5, 2)) {
  fit <- function(a, n1, c, n2) { e <- escalc(measure, ai = a, n1i = n1, ci = c, n2i = n2)
    r <- rma(yi, vi, data = e, method = "PM"); t <- if (measure == "RD") identity else exp
    round(c(est = t(r$b[1]), lo = t(r$ci.lb), hi = t(r$ci.ub)), 3) }
  ob1 <- d$n1i - d$m1i; ob2 <- d$n2i - d$m2i                     # observed denominators
  imor_ev <- function(a, ob, m, k) { p <- a / ob; o <- k * p / (1 - p); a + m * o / (1 + o) }
  out <- rbind(
    available_case = fit(d$ai, ob1, d$ci, ob2),
    missing_no_event = fit(d$ai, d$n1i, d$ci, d$n2i),             # ICA-0
    missing_treat_all_events = fit(d$ai + d$m1i, d$n1i, d$ci, d$n2i),  # extreme scenario 1
    missing_control_all_events = fit(d$ai, d$n1i, d$ci + d$m2i, d$n2i))  # extreme scenario 2
  for (k in imor) out <- rbind(out, setNames(list(fit(imor_ev(d$ai, ob1, d$m1i, k), d$n1i, imor_ev(d$ci, ob2, d$m2i, k), d$n2i)),
                                               paste0("IMOR_", k))[[1]])
  rownames(out)[-(1:4)] <- paste0("IMOR_", imor); out
}

if (sys.nframe() == 0) {
  a <- commandArgs(TRUE)
  if (length(a)) { d <- read.csv(a[1]); m <- if (length(a) > 1) a[2] else "RR"; r <- binary_meta(d, m)
    print(r$mh); print(r$re); print(r$pred); print(r$zero); if (!is.null(r$missing)) print(r$missing)
  } else {                                   # self-test on the BCG vaccine trials (metadat), 13 trials
    library(metadat); d <- with(dat.bcg, data.frame(study = author, ai = tpos, n1i = tpos + tneg, ci = cpos, n2i = cpos + cneg))
    r <- binary_meta(d, "RR")
    stopifnot(abs(exp(r$re$b[1]) - 0.49) < 0.02, r$re$tau2 > 0.2, r$pred$pi.lb < 0.2)  # pooled RR about 0.49, wide PI
    set.seed(2); d$m1i <- rpois(13, 5); d$m2i <- rpois(13, 5); print(missing_scenarios(d))
    cat(sprintf("RR %.2f (95%% CI %.2f to %.2f), PI %.2f to %.2f, tau2 %.2f; MH RR %.2f\n", r$pred$pred, r$pred$ci.lb,
                r$pred$ci.ub, r$pred$pi.lb, r$pred$pi.ub, r$re$tau2, exp(r$mh$b)))
    cat("binary_meta self-test passed\n")
  }
}
