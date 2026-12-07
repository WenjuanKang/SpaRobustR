# SpaRobustR v0.0.1 | Research prototype, not a validated package
# Usage: Rscript 01_pilot.R [cells.csv] [radius] [B] [output_dir] [type1] [type2]
# With no arguments, runs synthetic data. CSV must describe ONE tissue section.
# Required columns: x, y (same physical unit), cell_type; optional cell_id, sample_id.
# Dependency: install.packages("dbscan")

simulate_cells <- function(n = 5000L, seed = 42L) {
  set.seed(seed)
  x <- runif(n, 0, 1000); y <- runif(n, 0, 1000)
  w <- cbind(A = ifelse(x < 500, 0.72, 0.08),
             B = ifelse(x < 500, 0.24, 0.12),
             C = ifelse(x < 500, 0.04, 0.80))
  u <- runif(n)
  z <- 1L + as.integer(u > w[, 1]) + as.integer(u > w[, 1] + w[, 2])
  data.frame(cell_id = seq_len(n), x = x, y = y, cell_type = colnames(w)[z])
}

build_edges <- function(d, radius) {
  stopifnot(nrow(d) > 1L, is.finite(radius), radius > 0)
  xy <- as.matrix(d[, c("x", "y")])
  if (!is.numeric(xy) || any(!is.finite(xy))) stop("Coordinates must be finite numeric values")
  if (anyDuplicated(as.data.frame(xy))) warning("Duplicate coordinates: check segmentation / IDs")
  nb <- dbscan::frNN(xy, eps = radius, sort = FALSE)$id
  i <- rep(seq_len(nrow(xy)), lengths(nb))
  j <- unlist(nb, use.names = FALSE)
  keep <- i < j
  i <- i[keep]; j <- j[keep]
  if (!length(i)) stop("No edges; check radius and coordinate units")
  # Directed representation of an undirected graph; every edge counted twice.
  list(i = c(i, j), j = c(j, i), n = nrow(xy))
}

counts <- function(z, e, k) {
  O <- matrix(tabulate(z[e$i] + (z[e$j] - 1L) * k, nbins = k*k), k, k)
  nk <- tabulate(z, nbins = k)
  E <- length(e$i) / (as.double(e$n) * (e$n - 1)) *
    (tcrossprod(as.numeric(nk)) - diag(as.numeric(nk), nrow = k))
  list(O = O, E = E, n = nk)
}

make_Q <- function(k, p, target = NULL) {
  # Q[a,b] = P(new label b | original label a), a sensitivity assumption.
  # p is a per-cell flip probability for uniform, and per-target-cell for targeted.
  stopifnot(k >= 2, p >= 0, p <= 1)
  if (is.null(target)) {
    Q <- matrix(p/(k-1), k, k); diag(Q) <- 1-p
  } else {
    stopifnot(length(target) == 2, length(unique(target)) == 2, all(target %in% seq_len(k)))
    Q <- diag(k); a <- target[1]; b <- target[2]
    Q[a,a] <- Q[b,b] <- 1-p; Q[a,b] <- Q[b,a] <- p
  }
  Q
}

expected_counts <- function(base, Q) {
  # Exact first moments under independent relabeling of cells.
  # Not the expected log ratio. O/E are transformed separately.
  list(O = crossprod(Q, base$O %*% Q), E = crossprod(Q, base$E %*% Q))
}

relabel <- function(z, Q) {
  out <- z
  for (a in seq_len(nrow(Q))) {
    ix <- which(z == a)
    if (length(ix)) out[ix] <- sample.int(ncol(Q), length(ix), replace = TRUE, prob = Q[a,])
  }
  out
}

score <- function(O, E, eps = 0.5) log2((O + eps)/(E + eps))

run_pilot <- function(d, radius = 35, B = 100L, levels = c(0, .01, .05, .10, .15, .20),
                      min_expected = 20, min_effect = .25, seed = 42L,
                      output_dir = "pilot_results", target_names = NULL) {
  stopifnot(all(c("x", "y", "cell_type") %in% names(d)), B >= 2,
            all(is.finite(levels)), all(levels >= 0 & levels <= 1), 0 %in% levels)
  if ("sample_id" %in% names(d) && (anyNA(d$sample_id) || length(unique(d$sample_id)) != 1))
    stop("Use one tissue section per run; never connect independent sections")
  if ("cell_id" %in% names(d) && (anyNA(d$cell_id) || anyDuplicated(d$cell_id))) stop("Check cell IDs")
  d$cell_type <- trimws(as.character(d$cell_type))
  if (anyNA(d$cell_type) || any(d$cell_type == "")) stop("Missing cell labels")
  types <- sort(unique(d$cell_type)); k <- length(types); stopifnot(k >= 2)
  z <- match(d$cell_type, types); e <- build_edges(d, radius)
  base <- counts(z, e, k); s0 <- score(base$O, base$E)
  stopifnot(isTRUE(all.equal(base$O, t(base$O))), abs(sum(base$E)-length(e$i)) < 1e-6 * length(e$i))
  pairs <- which(upper.tri(base$O), arr.ind = TRUE)
  S0 <- s0[pairs]
  eligible <- base$E[pairs] >= min_expected & abs(S0) >= min_effect
  pair_names <- paste(types[pairs[,1]], types[pairs[,2]], sep = " / ")
  models <- list(uniform = NULL)
  if (!is.null(target_names)) {
    target <- match(target_names, types)
    if (length(target) != 2 || anyNA(target) || anyDuplicated(target)) stop("Invalid targeted cell types")
    models["targeted"] <- list(target)
  }
  set.seed(seed); all <- list(); idx <- 0L
  for (model in names(models)) for (p in sort(unique(levels))) {
    Q <- make_Q(k, p, models[[model]])
    # analytic curve: probability-weighted ratio of expected edge counts
    a <- expected_counts(base, Q)
    aa <- score(a$O, a$E)[pairs]
    sims <- matrix(NA_real_, nrow(pairs), B)
    obs <- exp <- matrix(0, k, k); flip <- numeric(B)
    elapsed <- system.time({
      for (b in seq_len(B)) {
        zz <- relabel(z, Q); flip[b] <- mean(zz != z)
        cc <- counts(zz, e, k); obs <- obs + cc$O; exp <- exp + cc$E
        # Undefined associations with no remaining expected support count as not retained.
        tmp <- score(cc$O, cc$E)[pairs]; tmp[cc$E[pairs] < min_expected] <- NA_real_
        sims[,b] <- tmp
      }
    })[["elapsed"]]
    # Baseline direction and non-negligible effect must both be retained.
    keep <- sign(S0) * sims >= min_effect
    keep[is.na(keep)] <- FALSE
    retain <- rowMeans(keep); retain[!eligible] <- NA_real_
    med <- apply(sims, 1, function(x) if (all(is.na(x))) NA_real_ else median(x, na.rm = TRUE))
    mean_count_score <- score(obs/B, exp/B)[pairs]
    idx <- idx + 1L
    all[[idx]] <- data.frame(pair = pair_names, type_a = types[pairs[,1]], type_b = types[pairs[,2]],
      model = model, p = p, realized_flip = mean(flip), original_score = S0,
      original_expected = base$E[pairs], eligible = eligible, analytic_score = aa,
      mc_ratio_of_means = mean_count_score, mc_median_score = med,
      retention = retain, mc_seconds = elapsed,
      analytic_mc_abs_error = abs(aa - mean_count_score), check.names = FALSE)
  }
  res <- do.call(rbind, all); rownames(res) <- NULL
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  write.csv(res, file.path(output_dir, "robustness_curves.csv"), row.names = FALSE)
  write.csv(data.frame(cell_type = types, n = base$n), file.path(output_dir, "cell_counts.csv"), row.names = FALSE)
  # First tested p with retention < 0.9. No assumption of monotonicity; right censored if none.
  thresh <- do.call(rbind, lapply(split(res[res$eligible,], list(res$model[res$eligible], res$pair[res$eligible]), drop=TRUE), function(t) {
    t <- t[order(t$p),]; bad <- t$p[t$retention < .9]
    data.frame(model = t$model[1], pair = t$pair[1], first_tested_failure = if(length(bad)) min(bad) else NA_real_,
               right_censored = !length(bad), max_tested = max(t$p))
  }))
  if (!is.null(thresh)) write.csv(thresh, file.path(output_dir, "first_failure.csv"), row.names = FALSE)
  png(file.path(output_dir, "retention_curves.png"), width = 1800, height = 900, res = 150)
  par(mfrow = c(1,length(models)), mar = c(5,5,3,1))
  for (model in names(models)) {
    dd <- res[res$model == model & res$eligible, , drop=FALSE]
    pp <- unique(dd$pair); cols <- hcl.colors(max(1,length(pp)), "Dark 3")
    plot(range(levels)*100, c(0,1), type="n", xlab="Relabeling probability (%)", ylab="Effect retention", main=model)
    abline(h=.9, lty=2, col="gray50")
    for (i in seq_along(pp)) {
      tt <- dd[dd$pair == pp[i],]; lines(tt$p*100, tt$retention, type="b", col=cols[i], pch=16)
    }
    if (length(pp) && length(pp) <= 12) legend("bottomleft", pp, col=cols, lty=1, pch=16, cex=.7, bty="n")
  }
  dev.off()
  writeLines(c(sprintf("Cells: %s; directed edges: %s; radius: %s", nrow(d), length(e$i), radius),
    sprintf("Eligible cross-type pairs: %s/%s; B: %s", sum(eligible), length(eligible), B),
    sprintf("Median absolute analytic-vs-MC log ratio difference: %.5f", median(res$analytic_mc_abs_error)),
    capture.output(sessionInfo())), file.path(output_dir,"run_log.txt"))
  print(head(res, 12)); invisible(res)
}

if (sys.nframe() == 0L) {
  if (!requireNamespace("dbscan", quietly=TRUE)) stop("Install dbscan: install.packages('dbscan')")
  a <- commandArgs(trailingOnly = TRUE)
  synthetic <- !length(a)
  d <- if(synthetic) simulate_cells() else read.csv(a[1], stringsAsFactors=FALSE, check.names=FALSE)
  radius <- if(length(a)>=2) as.numeric(a[2]) else 35
  B <- if(length(a)>=3) as.integer(a[3]) else 100L
  out <- if(length(a)>=4) a[4] else "pilot_results"
  target <- if(synthetic) c("A","B") else if(length(a)>=6) a[5:6] else NULL
  run_pilot(d, radius=radius, B=B, output_dir=out, target_names=target)
}
