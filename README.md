
# SpaRobustR

![SpaRobustR logo](logo.png)

**Quantifying the robustness of spatial cellular associations to annotation uncertainty**

[![Version](https://img.shields.io/badge/version-0.1.0-blue.svg)](DESCRIPTION)
[![R](https://img.shields.io/badge/R-%3E%3D4.3.0-blue.svg)](https://www.r-project.org/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE.md)
[![R-CMD-check](https://github.com/WenjuanKang/SpaRobustR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/WenjuanKang/SpaRobustR/actions)

## Overview

SpaRobustR is an R package for quantifying the sensitivity
of spatial cellular associations to cell-type annotation
uncertainty.

Spatial cellular association analyses commonly treat
cell-type annotations as fixed. However, annotation
disagreement can alter inferred cellular enrichment,
depletion and spatial relationships.

SpaRobustR provides an analytical framework for evaluating
how spatial association scores change under specified
label-transition scenarios, without repeatedly relabelling
individual cells or reconstructing spatial graphs.

The package supports uniform and directional perturbations,
empirical transition-matrix estimation, analytical prediction
of spatial association scores and scenario-specific breakdown
threshold estimation.

## Key features

- Analytical propagation of expected spatial edge counts.
- Fixed spatial graph representation.
- Uniform and directional annotation perturbations.
- Empirical estimation of label-transition matrices.
- Prediction of spatial association scores.
- Scenario-specific breakdown threshold estimation.
- Explicit assessment of expected edge support.
- Right-censored reporting when no failure is detected
  within the specified perturbation domain.
- Lightweight R implementation with documented functions.

## Requirements

- R >= 4.3.0
- dbscan

The core package does not require Python, external spatial
transcriptomics frameworks or a compiled SpaRobustR backend.

Additional packages may be required for the research
reproduction workflows.

## Installation

### Install from a local source directory

Download or clone this repository.

In R, run:

```r
install.packages(
  "path/to/SpaRobustR",
  repos = NULL,
  type = "source"
)
```

Replace `path/to/SpaRobustR` with the actual path to the
downloaded repository.

### Install from GitHub

Once the repository is publicly available, the package
can be installed using:

```r
install.packages("remotes")

remotes::install_github(
  "WenjuanKang/SpaRobustR"
)
```

The manuscript-associated release will be identified by
the version tag `v0.1.0`.

## Quick start

### 1. Load SpaRobustR

```r
library(SpaRobustR)
```

### 2. Simulate spatial cellular data

```r
d <- sr_simulate(
  n = 5000,
  seed = 42
)

head(d)
```

### 3. Construct a fixed spatial graph

```r
b <- sr_prepare(
  d,
  radius = 35
)
```

The spatial radius should be selected according to the
coordinate units and biological context of the dataset.

### 4. Specify uniform annotation uncertainty

```r
Q <- sr_uniform(
  b$types,
  p = 0.10
)

Q
```

The transition matrix represents a specified annotation
perturbation scenario.

### 5. Predict spatial association scores

```r
result <- sr_predict(b, Q)

result$score
```

Positive and negative scores represent enrichment and
depletion, respectively, relative to the association
model implemented by SpaRobustR.

### 6. Estimate an empirical transition matrix

```r
reference <- c("A", "A", "B", "B", "C", "C")

alternative <- c("A", "B", "B", "B", "C", "A")

Q_empirical <- sr_fit_transition(
  reference,
  alternative
)

Q_empirical
```

Paired annotations must refer to the same cells in
the same order.

The resulting matrix can be used to characterize
annotation disagreement between two labelling schemes.

### 7. Estimate breakdown thresholds

```r
frontier <- sr_frontier(
  b,
  directions = data.frame(
    from = "A",
    to = "B"
  ),
  max_error = 0.20,
  delta = 0.25,
  retained_fraction = 0.50,
  min_cells = 30
)

head(frontier)
```

The output summarizes scenario-specific failure
thresholds, expected edge support and right-censoring.

A right-censored result indicates that no failure was
identified within the evaluated perturbation domain.
It does not imply unlimited robustness.

## Public functions

| Function | Description |
|---|---|
| `sr_simulate()` | Generate simulated spatial cellular data |
| `sr_prepare()` | Prepare a fixed spatial graph and association statistics |
| `sr_uniform()` | Construct a uniform label-transition matrix |
| `sr_fit_transition()` | Estimate a transition matrix from paired annotations |
| `sr_predict()` | Predict perturbed spatial association scores |
| `sr_frontier()` | Estimate scenario-specific breakdown thresholds |

Detailed documentation is available through the
standard R help system.

```r
help(package = "SpaRobustR")

?sr_prepare

?sr_frontier
```

## Analytical framework

SpaRobustR represents spatial cellular associations
using a fixed spatial graph and a cell-type annotation
matrix.

A label-transition matrix specifies the probabilities
of transitions between cell types.

Expected edge counts are propagated analytically
through this transition matrix.

Association scores are then calculated from the
propagated expected counts.

The resulting scores should be distinguished from the
expectation of scores calculated independently across
randomly relabelled datasets.

Breakdown analysis identifies the first perturbation
level at which a specified effect or support criterion
is no longer satisfied.

## Research validation

SpaRobustR was evaluated using mathematical tests,
Monte Carlo simulations, numerical comparisons,
regression testing and empirical spatial
transcriptomics datasets.

### Numerical validation

- Core mathematical tests.
- Monte Carlo validation.
- Direct versus aggregated matrix comparison.
- Computational benchmarking.
- Regression testing against 72,390 ROI records.

The maximum numerical discrepancy in the direct versus
aggregated score comparison was 1.87e-13.

### Breast cancer Xenium analysis

- 167,780 cells.
- 416 eligible directional pair-scenario combinations.
- 10 effect failures.
- 0 support failures.

For an illustrative directional perturbation, the
breakdown threshold was 9.31% of source-cell labels,
corresponding to an expected global label change
of 1.91%.

### STHELAR lung cancer analysis

- 160,448 cells with valid paired annotations.
- 41 spatially held-out regions.
- 380 eligible region-pair observations.
- Lower MAE in 36 of 41 held-out regions.
- Pooled MAE of 0.3680.
- 20.17% lower pooled MAE relative to the
  source-rate-matched baseline.

The spatial hold-out validation was conducted within
one tissue section and does not represent independent
patient-level validation.

Alternative annotations are not assumed to be
biological ground truth.

## Software testing

The package has been tested using GitHub Actions on:

- Ubuntu Linux.
- Windows.
- macOS 15, Intel architecture (historical workflow).
- macOS 15, Apple Silicon ARM64 architecture.

A separate installation test was performed on
11 December 2026 using a downloaded repository
snapshot and an isolated R library.

All six exported functions were verified.

All ten software installation, basic functionality
and citation validation checks passed.

CITATION.cff was successfully validated against the
Citation File Format schema using cffr.

Historical test results refer to their respective
repository snapshots and commits.

## Research reproducibility

The repository separates the core R package from
historical research analysis workflows.

Research scripts, archived numerical results,
figure-generation materials and reproducibility
documentation are provided in the `analysis/` directory.

A separate archived result audit successfully verified
the availability of 15 required repository files and
the principal archived breast and lung cancer results.

The archived table audit can be run from the
`analysis/` directory:

```bash
Rscript audit_release_tables.R
```

Verification of archived numerical results should be
distinguished from complete reproduction starting
from the original spatial transcriptomics datasets.

The STHELAR Zarr-to-CSV preprocessing workflow and
complete clean-checkout figure reproduction require
additional verification.

See the following documentation:

- [Research reproducibility](analysis/README.md)
- [Reproduction guide](analysis/REPRODUCTION_RELEASE.md)
- [Manuscript figure mapping](analysis/FIGURE_MAPPING.md)
- [Software architecture](SOURCE_CODE.md)
- [Validation reports](analysis/validation/)
- [Data provenance and licensing](DATA_LICENSE.md)

## External datasets

### Breast cancer Xenium

10x Genomics, XeniumPreprintBreastCancerData.

https://zenodo.org/records/10076046

### STHELAR

Giraud-Sauveur et al.

STHELAR, a multi-tissue dataset linking spatial
transcriptomics and histology for cell type annotation.

https://doi.org/10.1038/s41597-026-06937-6

BioStudies accession:

https://doi.org/10.6019/S-BIAD2146

Hugging Face dataset:

https://huggingface.co/datasets/FelicieGS/STHELAR_40x

The original external datasets are not bundled with
the core R package.

External datasets and derived materials remain
subject to the applicable third-party licenses.

## Repository structure

| Path | Description |
|---|---|
| `R/` | Core software implementation |
| `man/` | R function documentation |
| `tests/` | Software and mathematical tests |
| `analysis/` | Research validation and reproducibility materials |
| `.github/workflows/` | Continuous integration |
| `DESCRIPTION` | Package metadata and dependencies |
| `NAMESPACE` | Exported software functions |
| `CITATION.cff` | Citation metadata |
| `NEWS.md` | Version history |
| `SOURCE_CODE.md` | Software architecture |
| `DATA_LICENSE.md` | External data licensing |
| `RELEASE_CHECKLIST.md` | Release preparation and validation records |

## Limitations

SpaRobustR evaluates annotation uncertainty under
specified label-transition models.

The analytical framework assumes independent,
class-conditional label transitions within each
evaluated scenario.

It does not directly model spatially correlated
annotation errors, segmentation uncertainty,
coordinate uncertainty or changes in spatial
graph topology.

The results quantify robustness to specified
annotation perturbations rather than establish
biological ground truth or causal cellular interactions.

## Citation

If you use SpaRobustR in your research, please cite
the software and acknowledge the associated manuscript.

Kang W, Hu J.

Quantifying the robustness of spatial cellular
associations to annotation uncertainty with SpaRobustR.

SpaRobustR, version 0.1.0.

https://github.com/WenjuanKang/SpaRobustR

Machine-readable citation metadata is available in
[CITATION.cff](CITATION.cff).

The version-specific archival DOI will be added
after the software release has been archived.

## Authors

### Wenjuan Kang

First author, co-corresponding author and
primary software maintainer.

Email: kwj518@163.com

ORCID: https://orcid.org/0000-0002-9727-5005

### Jiajian Hu

Second author, co-corresponding author and
software co-maintainer.

Email: mdrhu019@163.com

### Affiliation

Department of Radiation Oncology,
Cancer Hospital, Chinese Academy of Medical Sciences,
Beijing, China.

## Funding

This work was supported by the Natural Science
Foundation of Beijing Municipality
(grant number 7254409).

## Issues and support

Please report software issues and feature requests
through the GitHub Issues page:

https://github.com/WenjuanKang/SpaRobustR/issues

## License

SpaRobustR is distributed under the MIT License.

See [LICENSE.md](LICENSE.md) for details.

Third-party datasets remain subject to their
respective licenses.
