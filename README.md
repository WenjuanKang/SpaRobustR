# SpaRobustR

![SpaRobustR logo](logo.png)

**Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR**

[![Version](https://img.shields.io/badge/version-0.1.0-blue.svg)](https://github.com/WenjuanKang/SpaRobustR/releases/tag/v0.1.0)
[![DOI](https://zenodo.org/badge/github/1487122949.svg)](https://doi.org/10.5281/zenodo.25077679)
[![R](https://img.shields.io/badge/R-%3E%3D4.3.0-blue.svg)](https://www.r-project.org/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE.md)
[![R-CMD-check](https://github.com/WenjuanKang/SpaRobustR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/WenjuanKang/SpaRobustR/actions)

## Overview

SpaRobustR is an R package for quantifying the sensitivity of spatial cellular associations to cell-type annotation uncertainty. Spatial association analyses commonly treat cell-type annotations as fixed. However, annotation disagreement can alter inferred enrichment and depletion.

SpaRobustR evaluates how spatial association scores change under specified label-transition scenarios, without repeatedly relabelling individual cells or reconstructing spatial graphs. It supports uniform and directional perturbations, empirical transition-matrix estimation, analytical prediction of association scores and scenario-specific breakdown thresholds.

## Current release

| Item | Information |
|---|---|
| Software | SpaRobustR |
| Version | v0.1.0 |
| Release date | 11 December 2026 |
| License | MIT |
| Language | R |
| Minimum R version | 4.3.0 |
| GitHub release | [v0.1.0](https://github.com/WenjuanKang/SpaRobustR/releases/tag/v0.1.0) |
| Release commit | `bac69ed5eda416f1de8dada40ed7a0fe142859c4` |
| Version DOI | [10.5281/zenodo.25077680](https://doi.org/10.5281/zenodo.25077680) |
| Concept DOI | [10.5281/zenodo.25077679](https://doi.org/10.5281/zenodo.25077679) |

For reproducible research, use the version-specific DOI and corresponding release tag rather than the moving main branch. Documentation and validation reports added after release are maintained on main.

## Key features

- Analytical propagation of expected spatial edge counts on a fixed spatial graph.
- Uniform and directional annotation perturbations.
- Empirical estimation of label-transition matrices.
- Prediction of spatial association scores.
- Scenario-specific effect and support failure boundaries.
- Right-censored reporting when no failure is detected within the specified perturbation domain.
- Lightweight R implementation with six documented public functions.

## Requirements

- R >= 4.3.0
- dbscan

The core package does not require Python, external spatial transcriptomics frameworks or a compiled SpaRobustR backend. Additional packages may be required for research reproduction.

## Installation

### Install the released version from GitHub

```r
install.packages("remotes")
remotes::install_github("WenjuanKang/SpaRobustR", ref = "v0.1.0")
```

### Install using Git

```bash
git clone --branch v0.1.0 --single-branch --depth 1 https://github.com/WenjuanKang/SpaRobustR.git
```

```r
install.packages("dbscan")
install.packages("path/to/SpaRobustR", repos = NULL, type = "source")
```

Replace the example path with the actual cloned package directory. This installation route was successfully validated on Windows on 11 December 2026.

### Install from the Zenodo archive

Download and extract the source archive from https://doi.org/10.5281/zenodo.25077680. Install from the directory containing `DESCRIPTION`.

```r
install.packages("dbscan")
install.packages("path/to/extracted/SpaRobustR", repos = NULL, type = "source")
```

### Verify the installed version

```r
library(SpaRobustR)
packageVersion("SpaRobustR")
```

Expected package version: `0.1.0`.

## Quick start

### 1. Load SpaRobustR

```r
library(SpaRobustR)
```

### 2. Simulate spatial cellular data

```r
d <- sr_simulate(n = 5000, seed = 42)
head(d)
```

### 3. Construct a fixed spatial graph

```r
b <- sr_prepare(d, radius = 35)
```

Select the radius according to the coordinate units and biological context.

### 4. Specify uniform annotation uncertainty

```r
Q <- sr_uniform(b$types, p = 0.10)
Q
```

### 5. Predict spatial association scores

```r
result <- sr_predict(b, Q)
result$score
```

Positive and negative scores represent enrichment and depletion, respectively, relative to the random-label background. Expected score matrix for this example, rounded to four decimal places:

| Cell type | A | B | C |
|---|---:|---:|---:|
| A | 0.5319 | 0.1873 | -1.0604 |
| B | 0.1873 | 0.0694 | -0.2744 |
| C | -1.0604 | -0.2744 | 0.6928 |

### 6. Estimate an empirical transition matrix

```r
reference <- c("A", "A", "B", "B", "C", "C")
alternative <- c("A", "B", "B", "B", "C", "A")
Q_empirical <- sr_fit_transition(reference, alternative)
Q_empirical
```

| Reference / Alternative | A | B | C |
|---|---:|---:|---:|
| A | 0.5 | 0.5 | 0.0 |
| B | 0.0 | 1.0 | 0.0 |
| C | 0.5 | 0.0 | 0.5 |

Paired annotations must refer to the same cells in the same order. This matrix describes disagreement between labelling schemes, rather than biological misclassification probabilities.

### 7. Estimate breakdown thresholds

```r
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

The output summarizes scenario-specific failure thresholds, expected edge support and right-censoring. `max_error` is the expected global fraction of changed labels. Directional scenarios also report source-cell-scale thresholds. Right-censoring applies only to the evaluated perturbation domain.

## Public functions

| Function | Description |
|---|---|
| `sr_simulate()` | Generate simulated spatial cellular data |
| `sr_prepare()` | Prepare a fixed spatial graph and association statistics |
| `sr_uniform()` | Construct a uniform label-transition matrix |
| `sr_fit_transition()` | Estimate a transition matrix from paired annotations |
| `sr_predict()` | Predict perturbed spatial association scores |
| `sr_frontier()` | Estimate scenario-specific breakdown thresholds |

```r
help(package = "SpaRobustR")
?sr_prepare
?sr_frontier
```

## Analytical framework

For a fixed spatial graph, SpaRobustR aggregates observed and random-label expected edge counts by reference cell type. Under independent, class-conditional label transitions, a row-stochastic transition matrix Q propagates the count matrices through Q-transpose O Q and Q-transpose E Q. Association scores are calculated as log ratios of the propagated expected counts, not as the expectation of individual stochastic log ratios. Breakdown analysis identifies the first boundary followed by failure of a specified effect or expected-edge support criterion.

## Research validation

### Numerical validation

Mathematical tests, Monte Carlo comparisons, computational benchmarks and regression against 72,390 ROI records were conducted. Across 16 dataset/rate combinations, the maximum direct versus aggregated score discrepancy was 1.87e-13.

### Breast cancer Xenium analysis

| Metric | Result |
|---|---:|
| Cells | 167,780 |
| Eligible directional pair-scenario combinations | 416 |
| Effect failures | 10 |
| Support failures | 0 |

For the highlighted directional perturbation, the breakdown threshold was 9.31% of source-cell labels, corresponding to an expected global change of 1.91%.

### STHELAR lung cancer analysis

| Metric | Result |
|---|---:|
| Cells with valid paired annotations | 160,448 |
| Spatially held-out regions | 41 |
| Eligible region-pair observations | 380 |
| Regions with lower MAE | 36/41 |
| SpaRobustR pooled MAE | 0.3680 |
| Pooled MAE reduction relative to source-rate-matched baseline | 20.17% |

The spatial hold-out validation was conducted within one tissue section, not across independent patients. Alternative annotations are not assumed to be biological ground truth.

## Software testing

The released v0.1.0 commit passed GitHub Actions workflow #23 on Ubuntu, Windows and macOS 15 ARM64. A historical workflow also passed on macOS 15 Intel. Historical CI results refer to their respective commits. See [GitHub Actions](https://github.com/WenjuanKang/SpaRobustR/actions).

An initial isolated installation from a downloaded repository snapshot passed all 10 software and citation checks. On 11 December 2026, the public tagged source was cloned without interactive authentication and installed into an isolated R library. Environment: Windows x86-64, R 4.6.1, Git 2.56.1.windows.2, dbscan 1.3.0.

| Public release validation item | Status |
|---|---|
| Public release clone | PASS |
| Release commit verification | PASS |
| Isolated source installation | PASS |
| Package version verification | PASS |
| Six exported software functions | PASS |
| Spatial simulation | PASS |
| Spatial graph preparation | PASS |
| Uniform transition matrix | PASS |
| Spatial association prediction | PASS |
| Empirical transition estimation | PASS |
| Directional breakdown analysis | PASS |

Overall public release validation: 11/11 checks passed. The updated main-branch CITATION.cff passed schema and metadata validation using cffr 1.4.3.

## Research reproducibility

The repository separates the installed R package from historical research scripts, archived numerical results and figure-component workflows in `analysis/`. The final manuscript includes two main figures and a Supplementary Information document with Figures S1–S5. The [figure mapping](analysis/FIGURE_MAPPING.md) records their source evidence.

From the repository root:

```bash
cd analysis
Rscript audit_release_tables.R
```

The archived-result audit verified the availability of 15 required repository files and the principal archived breast and lung cancer results. This audit checks archived numerical results; it does not rerun the original models.

The analyses can be reproduced from the original datasets using the authors' research workflow. The public archive contains selected analysis scripts, derived outputs and instructions. Original datasets and additional preprocessing inputs are obtained separately. STHELAR array decoding into the standardized coordinate table is a separate preprocessing operation. Independent execution of the complete raw-data-to-figure workflow is outside the scope of the recorded release audits.

### Documentation and verification reports

- [Research reproducibility](analysis/README.md)
- [Reproduction guide](analysis/REPRODUCTION_RELEASE.md)
- [Manuscript figure mapping](analysis/FIGURE_MAPPING.md)
- [Software architecture](SOURCE_CODE.md)
- [Data provenance and licensing](DATA_LICENSE.md)
- [Release record](RELEASE_CHECKLIST.md)
- [Validation reports](analysis/validation/)
- [Public release validation](analysis/validation/SpaRobustR_Public_Release_Validation.txt)
- [Final citation metadata validation](analysis/validation/SpaRobustR_Final_CFF_Validation.txt)

Post-release reports and documentation updates are maintained on main. The v0.1.0 source archive is retained unchanged.

## External datasets

- Breast cancer Xenium: 10x Genomics, XeniumPreprintBreastCancerData, https://zenodo.org/records/10076046.
- STHELAR: Giraud-Sauveur et al., https://doi.org/10.1038/s41597-026-06937-6; BioStudies accession https://doi.org/10.6019/S-BIAD2146; annotation metadata https://huggingface.co/datasets/FelicieGS/STHELAR_40x.

The original external datasets are not bundled with the core R package. External datasets and derived materials remain subject to applicable licenses and attribution requirements.

## Repository structure

| Path | Description |
|---|---|
| `R/` | Core software implementation |
| `man/` | R function documentation |
| `tests/` | Software and mathematical tests |
| `analysis/` | Research validation and reproducibility materials |
| `analysis/validation/` | Software and archived-result validation reports |
| `.github/workflows/` | Continuous integration |
| `DESCRIPTION` | Package metadata and dependencies |
| `NAMESPACE` | Exported software functions |
| `CITATION.cff` | Machine-readable citation metadata |
| `NEWS.md` | Version history |
| `SOURCE_CODE.md` | Software architecture |
| `DATA_LICENSE.md` | External data licensing |
| `RELEASE_CHECKLIST.md` | Release and submission records |

## Limitations

SpaRobustR evaluates specified transition scenarios, assuming independent cell-level transitions with shared probabilities within each reference class. It does not directly model spatially correlated annotation errors, segmentation or coordinate uncertainty, or changes in graph topology. Results quantify conditional robustness rather than biological ground truth or causal cellular interactions.

## Citation

Kang, W., & Hu, J. (2026). SpaRobustR: Robustness of Spatial Cellular Associations to Annotation Uncertainty (Version v0.1.0) [Computer software]. Zenodo. https://doi.org/10.5281/zenodo.25077680

The version DOI identifies the fixed v0.1.0 archive. The [concept DOI](https://doi.org/10.5281/zenodo.25077679) represents all released versions.

```bibtex
@software{kang2026sparobustr,
  author    = {Kang, Wenjuan and Hu, Jiajian},
  title     = {{SpaRobustR}: Robustness of Spatial Cellular Associations to Annotation Uncertainty},
  year      = {2026},
  version   = {v0.1.0},
  publisher = {Zenodo},
  doi       = {10.5281/zenodo.25077680},
  url       = {https://doi.org/10.5281/zenodo.25077680}
}
```

Machine-readable citation metadata: [CITATION.cff](CITATION.cff).

## Associated manuscript

**Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR**

Wenjuan Kang and Jiajian Hu. Submitted to SoftwareX as an Original Software Publication on 11 December 2026. The software release and its Zenodo DOI are independent of the manuscript's publication status.

## Authors

- Wenjuan Kang — first author, co-corresponding author, primary software maintainer and primary editorial contact. Email: kwj518@163.com. ORCID: https://orcid.org/0000-0002-9727-5005.
- Jiajian Hu — second author, co-corresponding author and software co-maintainer. Email: mdrhu019@163.com.

### Affiliations

Both authors:

1. Department of Radiation Oncology, National Cancer Center/National Clinical Research Center for Cancer/Cancer Hospital, Chinese Academy of Medical Sciences (CAMS) and Peking Union Medical College (PUMC), Beijing 100021, China.
2. State Key Laboratory of Molecular Oncology, National Cancer Center/National Clinical Research Center for Cancer/Cancer Hospital, Chinese Academy of Medical Sciences (CAMS) and Peking Union Medical College (PUMC), Beijing 100021, China.

## Funding

Natural Science Foundation of Beijing Municipality (grant number 7254409; principal investigator: Wenjuan Kang).

## Issues and support

Report software issues and feature requests via [GitHub Issues](https://github.com/WenjuanKang/SpaRobustR/issues).

## License

SpaRobustR is distributed under the MIT License. See [LICENSE.md](LICENSE.md). Third-party datasets remain subject to their respective licenses.
