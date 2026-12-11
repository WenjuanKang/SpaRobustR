# Run from analysis/. Base R; no cell-level input needed.
read <- function(f) read.csv(f, stringsAsFactors = FALSE)
b <- subset(read("day5_results/relative_frontiers.csv"),
            dataset == "Full_section" & retained_fraction == 0)
stopifnot(nrow(b) == 416L, all(abs(b$source_rate_cap - 0.2) < 1e-9))
first <- pmin(b$effect_failure_source, b$support_failure_source, na.rm = TRUE)
stopifnot(sum(is.finite(first)) == 10L,
          sum(is.finite(b$support_failure_source)) == 0L)
v <- read("reference_outputs/Figure1/F_41_region_disagreement_and_gain.csv")
stopifnot(nrow(v) == 41L, sum(v$gain > 0) == 36L,
          max(abs(v$gain - (v$MAE_rate - v$MAE_spa))) < 1e-10,
          max(abs(v$disagreement - v$n_disagree/v$n_paired)) < 1e-10)
p <- subset(read("day7_results/summary_pooled.csv"), radius == 35 & delta == 0.25)
stopifnot(nrow(p) == 5L, all(p$n_pairs == 380), all(p$n_tiles == 41))
m <- setNames(p$MAE, p$method)
gain <- 100 * (1 - m["targeted"]/m["rate_matched"])
stopifnot(abs(gain - 20.17) < 0.02)
cat("Archived table checks passed.\n")
cat("Breast: 10/416 effect failures; 0 support failures.\n")
cat("Lung: 36/41 regions with positive MAE gain.\n")
cat(sprintf("Pooled MAE reduction: %.4f%%\n", gain))
