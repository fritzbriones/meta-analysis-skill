# Psychometric (Hunter-Schmidt) meta-analysis of correlations, value screens, and dominance weights
# from a meta-analytic correlation matrix. Base R only. source("psychometric.R").
# Use for reruns and audits of correlation-based meta-analyses; for new work prefer the multilevel/RVE
# model in run_meta.R on Fisher z (or r) and report the psychometric results as a sensitivity analysis.

# Bare-bones plus individual-correction (alpha) meta-analysis. rxx, ryy: reliabilities per row (impute missing first).
hs_meta <- function(r, n, rxx = 1, ryy = 1, cv = 0.80) {
  k <- length(r); N <- sum(n); rb <- sum(n * r) / N
  var_r <- sum(n * (r - rb)^2) / N
  var_e <- (1 - rb^2)^2 / (N / k - 1)                       # sampling-error variance (Hunter & Schmidt, 2004)
  A <- sum(n * sqrt(rxx * ryy)) / N                          # mean attenuation factor
  rho <- rb / A; sd_rho <- sqrt(max(var_r - var_e, 0)) / A
  z <- qnorm(1 - (1 - cv) / 2); se_rho <- sqrt(var_r / k) / A
  c(k = k, N = N, r = rb, SD_r = sqrt(var_r), rho = rho, SD_rho = sd_rho,
    CV_lo = rho - z * sd_rho, CV_hi = rho + z * sd_rho,     # credibility interval: spread of true effects
    CI_lo = rho - 1.96 * se_rho, CI_hi = rho + 1.96 * se_rho, # confidence interval: precision of the mean
    pct_var_artifact = 100 * min(var_e / var_r, 1))
}

# Value screen: rows to check against the paper before pooling (coding errors, reversed signs, corrected r > 1).
check_r <- function(r, n, rxx = 1, ryy = 1, id = seq_along(r), big = 0.90) {
  rc <- r / sqrt(rxx * ryy); med <- median(r)
  flag <- character(length(r))
  flag[abs(r) >= big] <- paste(flag[abs(r) >= big], "observed |r| very large;")
  flag[abs(rc) > 1] <- paste(flag[abs(rc) > 1], "corrected |r| > 1;")
  flag[sign(r) != sign(med) & abs(r) > 0.2] <- paste(flag[sign(r) != sign(med) & abs(r) > 0.2], "sign opposite to the rest: check reverse coding;")
  loo <- sapply(seq_along(r), function(i) hs_meta(r[-i], n[-i], rxx[-i], ryy[-i])["rho"])
  full <- hs_meta(r, n, rxx, ryy)["rho"]
  data.frame(id = id, r = r, n = n, r_corrected = round(rc, 3), rho_without = round(loo, 3),
             shift = round(loo - full, 3), flag = trimws(flag))[order(-abs(loo - full)), ]
}

# General dominance weights (equal to Johnson's relative weights within rounding for two predictors) and R^2,
# from a correlation matrix R (predictors first) and the vector ry of predictor-criterion correlations.
dominance <- function(R, ry) {
  p <- length(ry); r2 <- function(s) if (!length(s)) 0 else { b <- solve(R[s, s, drop = FALSE], ry[s]); sum(b * ry[s]) }
  w <- numeric(p)
  for (j in 1:p) { others <- setdiff(1:p, j); inc <- c()
    for (m in 0:(p - 1)) { subs <- if (m == 0) list(integer(0)) else lapply(combn(length(others), m, simplify = FALSE), function(ix) others[ix])  # index, since combn(5, 1) means 1:5
      inc <- c(inc, mean(sapply(subs, function(s) r2(c(s, j)) - r2(s)))) }
    w[j] <- mean(inc) }
  R2 <- r2(1:p); b <- solve(R, ry)
  list(beta = b, R2 = R2, weights = w, pct = 100 * w / R2,
       note = if (any(sign(b) != sign(ry))) "Suppression: a beta has the opposite sign to its correlation; do not read it as an effect" else "")
}

if (sys.nframe() == 0) {  # self-test on Banks et al. (2016, LQ) Appendix A
  eng <- data.frame(n = c(117,280,633,171,170,395,327,107,326,386,106),
                    r = c(.47,.28,.61,.32,.21,.53,.21,.46,-.57,.58,.28),
                    rxx = c(.95,.97,.95,.94,.91,.90,.79,.93,.89,.95,.91),
                    ryy = c(.88,.90,.86,.75,.86,.90,.96,.95,.94,.94,.90))
  m <- hs_meta(eng$r, eng$n, eng$rxx, eng$ryy)
  stopifnot(m["N"] == 3018, abs(m["rho"] - .37) < .005, abs(m["SD_rho"] - .38) < .005)  # matches the paper's Table 1
  print(round(m, 3)); print(head(check_r(eng$r, eng$n, eng$rxx, eng$ryy), 3))
  R <- matrix(c(1, .72, .72, 1), 2); d <- dominance(R, c(.48, .30))                     # AL, TL -> OCB
  stopifnot(abs(d$R2 - .235) < .002, abs(d$weights[1] - .188) < .002)                    # matches Tables 2 and 3
  print(lapply(d, function(x) if (is.numeric(x)) round(x, 3) else x)); cat("psychometric self-test passed\n")
}
