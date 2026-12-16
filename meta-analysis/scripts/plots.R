#!/usr/bin/env Rscript
# Publication figures for a meta-analysis (PNG at 300 dpi and PDF).
# Usage:
#   Rscript plots.R --data effects.csv --out figs [--measure yi|ROM|SMD] [--label "Log ratio of means"]
#                   [--moderator hours] [--rob rob.csv] [--arms arms.csv] [--backtransform exp]
# effects.csv: as for run_meta.R (study_id, es_id, yi/vi or raw columns).
# rob.csv: study_id, D1..Dk (low / some / high, or low / moderate / serious / critical), overall.
# arms.csv: as for run_nma.R (study, treatment, ...), for the network graph.
suppressPackageStartupMessages({library(metafor); library(ggplot2)})
args <- commandArgs(trailingOnly = TRUE)
opt <- list(measure = "yi", out = "figs", label = "Effect size", moderator = NA, rob = NA, arms = NA, backtransform = NA)
for (i in seq(1, length(args), 2)) opt[[sub("^--", "", args[i])]] <- args[i + 1]
dir.create(opt$out, showWarnings = FALSE, recursive = TRUE)
save_both <- function(name, w, h, expr) {
  for (dev in c("png", "pdf")) {
    f <- file.path(opt$out, paste0(name, ".", dev))
    if (dev == "png") png(f, width = w, height = h, units = "in", res = 300) else pdf(f, width = w, height = h)
    eval.parent(substitute(expr)); dev.off()
  }
  cat("wrote", name, "\n")
}
made <- character(0)
if (!is.null(opt$data)) {
  d <- read.csv(opt$data, stringsAsFactors = FALSE)
  if (opt$measure %in% c("ROM", "SMD")) d <- escalc(measure = opt$measure, m1i = m1, sd1i = sd1, n1i = n1, m2i = m2, sd2i = sd2, n2i = n2, data = d)
  d <- d[is.finite(d$yi) & is.finite(d$vi) & d$vi > 0, ]
  V <- vcalc(vi, cluster = study_id, obs = es_id, data = d, rho = 0.6)
  agg <- aggregate(escalc(yi = yi, vi = vi, data = d), cluster = study_id, V = V, addk = TRUE)
  m <- rma(yi, vi, data = agg, slab = agg$study_id, test = "knha")
  bt <- if (!is.na(opt$backtransform) && opt$backtransform == "exp") exp else NULL
  ref <- if (is.null(bt)) 0 else 1
  # 1 Forest plot with prediction interval, studies ordered by effect
  save_both("forest", 8, max(4, 0.28 * nrow(agg) + 2.5), {
    forest(m, order = "obs", addpred = TRUE, transf = bt, refline = ref, header = c("Study", "Estimate [95% CI]"),
           xlab = paste0(opt$label, "\nDiamond: pooled estimate and 95% CI; dashed line: 95% prediction interval"),
           mlab = sprintf("RE model: k = %d, tau = %.2f, I2 = %.0f%%", m$k, sqrt(m$tau2), m$I2), cex = 0.8)
  }); made <- c(made, "forest")
  # 2 Contour-enhanced funnel plot (only meaningful with >= 10 studies)
  if (m$k >= 10) {
    save_both("funnel_contour", 6.5, 5.5, {
      funnel(m, level = c(90, 95, 99), shade = c("white", "gray75", "gray55"), refline = 0, legend = "topright", xlab = opt$label)
    }); made <- c(made, "funnel_contour")
  }
  # 3 Baujat plot (influence and contribution to heterogeneity)
  if (m$k >= 3) { save_both("baujat", 6.5, 5.5, baujat(m, symbol = "slab")); made <- c(made, "baujat") }
  # 4 Leave-one-out forest
  if (m$k >= 3) {
    lo <- leave1out(m)
    save_both("leave_one_out", 7, max(3.5, 0.25 * m$k + 2), {
      forest(lo$estimate, ci.lb = lo$ci.lb, ci.ub = lo$ci.ub, slab = paste("without", agg$study_id), refline = coef(m), xlab = paste(opt$label, "(pooled, one study left out)"), cex = 0.8)
    }); made <- c(made, "leave_one_out")
  }
  # 5 Bubble plot for a continuous moderator (study-level mean of the moderator)
  if (!is.na(opt$moderator) && opt$moderator %in% names(d)) {
    mv <- tapply(d[[opt$moderator]], d$study_id, mean, na.rm = TRUE); agg$mod <- mv[as.character(agg$study_id)]
    mr <- rma(yi, vi, mods = ~ mod, data = agg, test = "knha")
    save_both("bubble", 6.5, 5.5, regplot(mr, xlab = opt$moderator, ylab = opt$label, pi = TRUE, legend = TRUE))
    made <- c(made, "bubble")
  }
}
# 6 Risk-of-bias traffic light and summary bar (robvis-style)
if (!is.na(opt$rob)) {
  rb <- read.csv(opt$rob, stringsAsFactors = FALSE, check.names = FALSE)
  long <- do.call(rbind, lapply(setdiff(names(rb), "study_id"), function(dm) data.frame(study = rb$study_id, domain = dm, judgement = tolower(rb[[dm]]))))
  lv <- c("low", "some", "moderate", "high", "serious", "critical", "no information")
  long$judgement <- factor(long$judgement, levels = intersect(lv, unique(long$judgement)))
  cols <- c(low = "#2E7D32", some = "#F9A825", moderate = "#F9A825", high = "#C62828", serious = "#C62828", critical = "#6A1B1A", `no information` = "#9E9E9E")
  long$domain <- factor(long$domain, levels = setdiff(names(rb), "study_id"))
  g1 <- ggplot(long, aes(domain, study, fill = judgement)) + geom_point(shape = 21, size = 6, colour = "white") +
    scale_fill_manual(values = cols, drop = TRUE, name = "Judgement") + scale_y_discrete(limits = rev(unique(long$study))) +
    labs(x = NULL, y = NULL) + theme_minimal(base_size = 11) + theme(panel.grid = element_blank(), legend.position = "bottom")
  ggsave(file.path(opt$out, "rob_traffic_light.png"), g1, width = 7, height = max(3, 0.3 * nrow(rb) + 1.5), dpi = 300, bg = "white")
  ggsave(file.path(opt$out, "rob_traffic_light.pdf"), g1, width = 7, height = max(3, 0.3 * nrow(rb) + 1.5))
  g2 <- ggplot(long, aes(y = domain, fill = judgement)) + geom_bar(position = "fill", width = 0.7) +
    scale_x_continuous(labels = scales::percent) + scale_fill_manual(values = cols, drop = TRUE, name = "Judgement") +
    scale_y_discrete(limits = rev(levels(long$domain))) + labs(x = "Share of studies", y = NULL) + theme_minimal(base_size = 11) + theme(legend.position = "bottom")
  ggsave(file.path(opt$out, "rob_summary.png"), g2, width = 7, height = 3.2, dpi = 300, bg = "white"); ggsave(file.path(opt$out, "rob_summary.pdf"), g2, width = 7, height = 3.2)
  made <- c(made, "rob_traffic_light", "rob_summary"); cat("wrote rob plots\n")
}
# 7 Network graph (nodes sized by participants, edges by number of trials)
if (!is.na(opt$arms)) {
  suppressPackageStartupMessages(library(igraph))
  a <- read.csv(opt$arms, stringsAsFactors = FALSE)
  e <- do.call(rbind, lapply(split(a, a$study), function(s) if (nrow(s) > 1) t(combn(sort(s$treatment), 2)) else NULL))
  ed <- aggregate(list(trials = rep(1, nrow(e))), by = list(from = e[, 1], to = e[, 2]), FUN = sum)
  g <- graph_from_data_frame(ed, directed = FALSE)
  np <- tapply(a$n, a$treatment, sum)[V(g)$name]
  save_both("network", 6.5, 6.5, {
    plot(g, layout = layout_in_circle(g), vertex.size = 8 + 22 * sqrt(np / max(np)), vertex.color = "#BBDEFB", vertex.frame.color = "#1565C0",
         vertex.label.color = "black", vertex.label.cex = 0.8, edge.width = 1 + 2 * ed$trials, edge.color = "gray50",
         edge.label = ed$trials, edge.label.cex = 0.7, edge.label.color = "#C62828")
    title(sub = "Node size: participants; edge width and label: number of trials", cex.sub = 0.8)
  }); made <- c(made, "network")
}
cat("Figures:", paste(made, collapse = ", "), "\n")
