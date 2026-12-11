
# SpaRobustR <img src="logo.png" align="right" width="150" alt="SpaRobustR logo"/>

**Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR**

![Version](https://img.shields.io/badge/version-0.1.0-blue)
![R](https://img.shields.io/badge/R-%E2%89%A54.3.0-blue)
![License](https://img.shields.io/badge/license-MIT-green)
[![R-CMD-check](https://github.com/WenjuanKang/SpaRobustR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/WenjuanKang/SpaRobustR/actions)

> Development status: private release candidate. The public software release and permanent archival DOI are pending.

## Overview

SpaRobustR is an R package for quantifying the robustness of spatial cellular associations to cell-type annotation uncertainty.

It analytically propagates specified cell-type label transitions through a fixed spatial graph and identifies scenario-specific breakdown thresholds at which spatial associations no longer satisfy predefined effect or expected-count support criteria.

SpaRobustR is designed for downstream sensitivity analysis rather than cell-type annotation or correction of cell identities.

## Key features

- Matrix-based analytical propagation of cell-type label transitions.
- Uniform and directional annotation perturbation scenarios.
- Absolute and relative effect-retention thresholds.
- Scenario-specific effect and support breakdown boundaries.
- Empirical transition-matrix estimation from paired annotations.
- Prediction of alternative-annotation spatial association scores.
- Explicit treatment of right-censored breakdown thresholds.
- Numerical validation and reproducible research workflows.

## Installation

SpaRobustR requires R >= 4.3.0.

Install the required dependency:

```r
install.packages("dbscan")
```

For the current private release candidate, install from an authorized local repository checkout:

```bash
R CMD INSTALL .
```

Public GitHub installation instructions will be finalized when version 0.1.0 is released.

## Quick start

```r
library(SpaRobustR)

# Generate a simulated spatial dataset
d <- sr_simulate(n = 5000, seed = 42)

# Construct and aggregate the spatial graph
b <- sr_prepare(d, radius = 35)

# Define a uniform annotation transition
Q <- sr_uniform(b$types, p = 0.10)

# Predict spatial association scores
result <- sr_predict(b, Q)
result$score

# Estimate directional breakdown thresholds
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

## Input data

Provide one tissue section at a time with the following columns:

| Column | Description |
|---|---|
| x | Numeric spatial x coordinate |
| y | Numeric spatial y coordinate |
| cell_type | Reference cell-type annotation |
| cell_id | Optional unique cell identifier |
| sample_id | Optional sample identifier |

Spatial coordinates and neighborhood radii must use consistent physical units.

Use `sr_fit_transition(reference, alternative)` to estimate transition probabilities from paired annotations. Independent calibration data should be used when evaluating prediction performance.

## Main functions

| Function | Purpose |
|---|---|
| `sr_simulate()` | Generate simulated spatial cell data |
| `sr_prepare()` | Construct the spatial graph and aggregate edge counts |
| `sr_uniform()` | Define uniform label-transition probabilities |
| `sr_fit_transition()` | Estimate transitions from paired annotations |
| `sr_predict()` | Predict expected counts and spatial association scores |
| `sr_frontier()` | Estimate effect and support breakdown thresholds |

## Analytical framework

SpaRobustR represents cell-type annotation perturbations using a row-stochastic transition matrix Q.

Under independent, class-homogeneous label transitions, expected observed and null edge counts are propagated analytically:

```r
O_perturbed <- t(Q) %*% O %*% Q
E_perturbed <- t(Q) %*% E %*% Q
```

The mean-count enrichment score is defined as the pseudocount-adjusted log2 ratio of these expected counts.

The breakdown threshold identifies the first perturbation boundary at which a predefined effect or expected-count support criterion fails.

This framework avoids repeated cell-level graph operations during scenario evaluation.

## Research validation

SpaRobustR was evaluated using simulated spatial datasets and two public Xenium tissue sections.

### Numerical validation

- Simulated datasets containing 5,000, 20,000 and 100,000 cells.
- Monte Carlo validation of analytical mean-count enrichment.
- Direct cell-level versus aggregated matrix comparisons.
- Maximum absolute enrichment-score discrepancy of 1.87e-13 across 16 uniform-transition test conditions.
- Core mathematical tests and regression against 72,390 previously computed ROI records.

### Breast cancer Xenium

The breast cancer dataset contains 167,780 cells.

Across 12 directional transition scenarios, 10 effect failures were identified among 416 eligible pair-scenario combinations.

For the association between DCIS 2 and proliferating invasive tumor cells, a hypothetical transition from invasive tumor cells to DCIS 2 crossed the depletion threshold at 9.31% source-cell relabelling, corresponding to 1.91% expected global label change.

These results illustrate the importance of transition direction in conditional spatial robustness assessment.

### STHELAR lung cancer Xenium

Empirical validation used 160,448 cells with valid paired reference and SingleR annotations.

Spatially held-out evaluation comprised 380 eligible region-pair observations across 41 regions at a neighborhood radius of 35 micrometres and a minimum absolute effect threshold of 0.25.

| Method | Pooled MAE | Balanced accuracy |
|---|---:|---:|
| SpaRobustR | 0.368 | 82.82% |
| Rate matched | 0.461 | 79.37% |
| Uniform support | 0.521 | 71.88% |
| Uniform | 0.539 | 70.87% |
| No change | 0.607 | 50.00% |

SpaRobustR reduced pooled MAE by 20.17% relative to the source-rate-matched baseline and achieved lower MAE in 36 of 41 held-out regions.

The validation evaluates alternative-annotation spatial scores within one tissue section, rather than generalization across independent patients.

## Reproducibility

The `analysis/` directory contains research scripts and instructions for reproducing development experiments.

Public data sources:

- Breast cancer Xenium: [Zenodo 10076046](https://zenodo.org/records/10076046).
- STHELAR lung cancer: [BioStudies S-BIAD2146](https://doi.org/10.6019/S-BIAD2146).
- STHELAR paired annotation metadata: [STHELAR_40x](https://huggingface.co/datasets/FelicieGS/STHELAR_40x).

Raw external datasets are not distributed with the R package.

Manuscript-specific figure scripts, source data and remaining preprocessing steps are being consolidated for the public release.

See [analysis/README.md](analysis/README.md) for the research workflow.


## Software testing

SpaRobustR has been successfully tested using GitHub Actions across multiple operating systems and hardware architectures.

| Platform | Architecture | Workflow | Status |
|---|---|---|---|
| Ubuntu Linux | x86_64 | #4 and #11 | Passed |
| Windows | x86_64 | #4 and #11 | Passed |
| macOS 15 | Intel x86_64 | #4 | Passed |
| macOS 15 | Apple Silicon ARM64 | #11 | Passed |

The latest cross-platform R package checks passed in workflow #11 on Ubuntu, Windows and macOS 15 (Apple Silicon ARM64).

The original package also passed R CMD check on R 4.3.1 / Ubuntu 20.04.6 with manual and vignette checks disabled.

Core mathematical tests and regression against 72,390 previously computed ROI records were completed during software development.

See [GitHub Actions](https://github.com/WenjuanKang/SpaRobustR/actions) for continuous integration results.


## Scope and limitations

SpaRobustR assumes a fixed spatial graph and independent, class-homogeneous label transitions.

It does not infer true cell identities, actual misclassification rates, uncertainty intervals, segmentation errors or biological causation.

Disagreement between alternative annotation methods should not be interpreted as proof of misclassification.

Breakdown thresholds are conditional on the specified perturbation scenarios, graph and retention criteria.

## Authors and maintenance

| Author | Role |
|---|---|
| Wenjuan Kang | First author, co-corresponding author and primary software maintainer |
| Jiajian Hu | Co-corresponding author and software co-maintainer |

Department of Radiation Oncology, Cancer Hospital, Chinese Academy of Medical Sciences, Beijing, China.

**Corresponding authors**

- Wenjuan Kang: kwj518@163.com
- Jiajian Hu: mdrhu019@163.com

Wenjuan Kang ORCID: [0000-0002-9727-5005](https://orcid.org/0000-0002-9727-5005).

## Citation

Associated manuscript:

**Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR**

Wenjuan Kang and Jiajian Hu.

Software citation metadata are provided in [CITATION.cff](CITATION.cff).

For the installed R package:

```r
citation("SpaRobustR")
```

The permanent software version DOI will be added after the official release.

## Funding

This work was supported by the Natural Science Foundation of Beijing Municipality (grant number 7254409).

## License

MIT License.

Copyright (c) 2026 Wenjuan Kang.

See [LICENSE.md](LICENSE.md) for the full license text.
