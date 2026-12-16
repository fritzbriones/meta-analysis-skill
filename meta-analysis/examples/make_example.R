# Simulated example data (not real trials): 14 studies, 1-4 effects each, profits as ratio of means
set.seed(42); rows <- list(); id <- 0
cats <- c("task","task","task","change","change","relations","external","task","change","task","external","task","change","task")
for (s in 1:14) { k <- sample(1:4, 1); n <- sample(80:600, 1); te <- rnorm(1, 0.08, 0.06)
  for (j in 1:k) { id <- id + 1; m2 <- 100; m1 <- m2 * exp(te + rnorm(1, 0, 0.03))
    rows[[id]] <- data.frame(study_id = sprintf("S%02d", s), es_id = id, m1 = m1, sd1 = 90, n1 = n, m2 = m2, sd2 = 90, n2 = n,
      category = cats[s], rob = sample(c("low","some","high"), 1), itt = sample(0:1, 1, prob = c(.2,.8)), published = sample(0:1, 1)) } }
write.csv(do.call(rbind, rows), "example_effects.csv", row.names = FALSE)
