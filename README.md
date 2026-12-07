# SpaRobustR

**Version 0.1.0 — private release candidate (not yet public).**

Analytical sensitivity analysis of spatial cellular associations to cell-type label changes.

Install from the repository root with `R CMD INSTALL .` (requires R >= 4.3 and dbscan).

```r
library(SpaRobustR)
d <- sr_simulate(5000)
b <- sr_prepare(d, radius = 35)
Q <- sr_uniform(b$types, p = 0.1)
sr_predict(b, Q)$score
f <- sr_frontier(b, directions = data.frame(from = "A", to = "B"))
head(f)
```

Provide one tissue section at a time, with x, y in consistent physical units and a cell_type column. A reference-to-alternative transition matrix can be estimated from paired labels using `sr_fit_transition()`; use independent calibration data when evaluating predictions.

The graph is held fixed. For independent per-cell label transitions, the expected directed edge-count matrices are `t(Q) %*% O %*% Q` and `t(Q) %*% E %*% Q`. The score is their pseudocount-adjusted log2 ratio, not the expectation of the log ratio. The frontier is scenario-specific and right-censored when no failure occurs in the feasible domain. It does not infer actual misclassification rates, uncertainty intervals, spatially correlated errors or biological causation. Distinct label sets are supported by `sr_predict`; `sr_frontier` evaluates specified uniform or one-way transfers within observed reference types. No private or external raw data are distributed.

## Status

The original core package was installed and checked on R 4.3.1 / Ubuntu 20.04.6 (`R CMD check --no-manual --no-vignettes`: Status OK). Regression against 72,390 previously computed ROI records passed across 10 output fields. The new repository layout and CI have not yet been run. Cross-platform checks, confirmed authorship and license, and a DOI are pending.

See [analysis/README.md](analysis/README.md) for the historical experimental workflow and data requirements. Raw data and analysis outputs are not distributed in this candidate.
