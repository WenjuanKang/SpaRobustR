# SpaRobustR <img src="logo.png" align="right" width="145" alt="SpaRobustR hexagonal logo" />

**Analytical sensitivity analysis of spatial cellular associations to cell-type label changes.**

![Version](https://img.shields.io/badge/version-0.1.0-blue)
![R](https://img.shields.io/badge/R-%E2%89%A5%204.3-276DC3)
![License](https://img.shields.io/badge/license-MIT-green)

**Development status:** private release candidate (not yet public). No release DOI has been assigned.

## Overview

SpaRobustR is an R package for quantifying how specified cell-type label transitions affect spatial cellular associations on a fixed spatial graph. It propagates expected edge counts analytically and estimates scenario-specific breakdown frontiers for effect size and expected edge support.

## Features

- Matrix-based analytical propagation of label-transition probabilities.
- Uniform and directional sensitivity scenarios, with absolute and relative effect thresholds.
- Transition matrix estimation from paired cell-type annotations.
- Distinct effect and support breakdown boundaries, including right-censoring.
- Reproducible development benchmarks and core mathematical tests.

## Installation

Requires R >= 4.3 and `dbscan`. Install `dbscan` if needed:

```r
install.packages("dbscan")
```

From an authorized local checkout or extracted repository root, run in a terminal:

```sh
R CMD INSTALL .
```

The GitHub repository is currently private; public installation instructions will be finalized at release.

## Quick start

```r
library(SpaRobustR)

d <- sr_simulate(n = 5000, seed = 42)
b <- sr_prepare(d, radius = 35)
Q <- sr_uniform(b$types, p = 0.10)
result <- sr_predict(b, Q)
result$score

frontier <- sr_frontier(
  b,
  directions = data.frame(from = "A", to = "B"),
  max_error = 0.20,
  delta = 0.25,
  retained_fraction = 0.50,
  min_cells = 30
)
head(frontier)
```

Provide one tissue section at a time, with numeric `x` and `y` coordinates in consistent physical units and a `cell_type` column. Optional `cell_id` and `sample_id` columns are checked when provided. Use `sr_fit_transition(reference, alternative)` to estimate a row-stochastic transition matrix from paired labels; use independent calibration data when evaluating predictions.

## Main functions

| Function | Purpose |
| --- | --- |
| `sr_simulate()` | Generate simulated spatial cell data |
| `sr_prepare()` | Build the spatial graph and aggregate edge counts |
| `sr_uniform()` | Define a uniform label transition matrix |
| `sr_fit_transition()` | Estimate transitions from paired annotations |
| `sr_predict()` | Predict expected edge counts and association scores |
| `sr_frontier()` | Estimate scenario-specific effect and support breakdown boundaries |

## Method and scope

The graph is held fixed. For independent per-cell label transitions, the expected directed edge-count matrices are `t(Q) %*% O %*% Q` and `t(Q) %*% E %*% Q`. The association score is the pseudocount-adjusted log2 ratio of these expected counts, not the expected log ratio. Frontiers are scenario-specific and right-censored when no failure occurs in the feasible domain. Distinct label sets are supported by `sr_predict()`; `sr_frontier()` evaluates specified uniform or one-way transfers within observed reference types.

The package does not infer true labels, actual misclassification rates, uncertainty intervals, spatially correlated label errors, or biological causation. Disagreement between annotation methods is not proof of misclassification.

## Development validation

- Simulated datasets: 5,000–100,000 cells.
- Breast cancer Xenium: 167,780 cells; 8,052-cell pilot ROI and whole-section analyses.
- STHELAR lung cancer Xenium: 161,000 cells; 160,448 paired annotations and within-section spatial hold-out validation.
- The original core package passed `R CMD check --no-manual --no-vignettes` on R 4.3.1 / Ubuntu 20.04.6 and regression against 72,390 previously computed ROI records.

The lung validation is based on one external section, not independent patients. Alternative annotations are not ground truth. Cross-platform CI has been triggered, but complete logs for the updated package are pending. See [analysis/README.md](analysis/README.md) for the development workflow, data sources, and remaining reproducibility tasks. Raw external datasets are not distributed with the package.

### Held-out annotation comparison

In the STHELAR lung section, spatial hold-out validation was evaluated on 380 eligible associations across 41 regions, restricted to cell categories shared by both annotation methods (radius: 35 µm; minimum absolute effect: 0.25). The target is the association score computed from alternative annotations, not a ground-truth label.

| Method | MAE (lower is better) | Balanced accuracy |
| --- | ---: | ---: |
| SpaRobustR | 0.368 | 82.82% |
| Rate matched | 0.461 | 79.37% |
| Uniform (target support) | 0.521 | 71.88% |
| Uniform | 0.539 | 70.87% |
| No change | 0.607 | 50.00% |

Compared with the rate-matched baseline, the full transition matrix reduced pooled MAE by 20.17%. These are descriptive within-section results; the regions are not independent patients.

## Authors and maintenance

| Author | Role |
| --- | --- |
| Wenjuan Kang | Software development, implementation, validation, and primary maintenance |
| Jiajian Hu | Data updates and co-maintenance |

Primary contact: Wenjuan Kang — kwj518@163.com.

## Citation

Software citation metadata are provided in [CITATION.cff](CITATION.cff) in author order. Use `citation("SpaRobustR")` for the installed R package. A final release DOI and manuscript citation will be added when available.

## License

MIT. Copyright (c) 2026 Wenjuan Kang. See [LICENSE.md](LICENSE.md) for the full license text. Public release remains subject to applicable contributor and institutional permissions.
