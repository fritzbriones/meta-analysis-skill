# Effect-size conversions to Cohen's d / Hedges' g with variances.
# source("es_convert.R"); each function returns c(d, v_d, g, v_g). Record the formula used per row.
J <- function(n1, n2) 1 - 3 / (4 * (n1 + n2) - 9)              # small-sample correction
v_d <- function(d, n1, n2) (n1 + n2) / (n1 * n2) + d^2 / (2 * (n1 + n2))
out <- function(d, n1, n2) { v <- v_d(d, n1, n2); j <- J(n1, n2); c(d = d, v_d = v, g = j * d, v_g = j^2 * v) }
d_means <- function(m1, sd1, n1, m2, sd2, n2) {                   # independent groups, post-test
  sp <- sqrt(((n1 - 1) * sd1^2 + (n2 - 1) * sd2^2) / (n1 + n2 - 2)); out((m1 - m2) / sp, n1, n2) }
sd_from_se <- function(se, n) se * sqrt(n)                         # convert a reported SE of a mean to SD first!
d_t <- function(t, n1, n2) out(t * sqrt(1 / n1 + 1 / n2), n1, n2)  # independent-samples t
d_F <- function(F, n1, n2, sign = 1) d_t(sign * sqrt(F), n1, n2)   # F with 1 numerator df; sign from the means
d_r <- function(r, n1, n2) out(2 * r / sqrt(1 - r^2), n1, n2)      # point-biserial r, roughly equal groups
d_or <- function(or, n1, n2) out(log(or) * sqrt(3) / pi, n1, n2)   # logit method (Chinn, 2000)
d_chi2 <- function(chi2, n1, n2, sign = 1) d_r(sign * sqrt(chi2 / (n1 + n2)), n1, n2)  # 2x2 chi-square, df = 1
r_from_d <- function(d, n1, n2) { a <- (n1 + n2)^2 / (n1 * n2); d / sqrt(d^2 + a) }
if (sys.nframe() == 0) {  # self-test with known values
  stopifnot(abs(d_t(2, 50, 50)["d"] - 0.4) < 1e-9)
  stopifnot(abs(d_means(10, 2, 50, 9, 2, 50)["d"] - 0.5) < 1e-9)
  stopifnot(abs(d_r(r_from_d(0.5, 50, 50), 50, 50)["d"] - 0.5) < 1e-9)
  stopifnot(abs(d_F(4, 50, 50)["d"] - 0.4) < 1e-9)
  print(round(rbind(t = d_t(2, 50, 50), means = d_means(10, 2, 50, 9, 2, 50), or = d_or(2, 100, 100)), 4)); cat("es_convert self-test passed\n")
}
