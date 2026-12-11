# SpaRobustR: Research reproducibility

## Associated manuscript

**Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR**

Wenjuan Kang and Jiajian Hu. Submitted to SoftwareX as an Original Software Publication on 11 December 2026.

Software version: 0.1.0. Fixed source: https://github.com/WenjuanKang/SpaRobustR/tree/v0.1.0. Version DOI: https://doi.org/10.5281/zenodo.25077680.

## Overview

This directory contains selected research analysis scripts, numerical validation results, figure-component workflows and archived source tables. Research workflows are separate from the core R package. Historical filenames and directory names are retained to preserve existing dependencies. Post-release reports and documentation are maintained on main; the v0.1.0 source archive is unchanged.

## Directory structure

| Directory or file | Description |
|---|---|
| `day4_results/` | Monte Carlo validation and computational benchmarks |
| `day5_results/` | Breast cancer directional sensitivity analysis |
| `day6_results/` | External annotation comparison |
| `day7_results/` | Spatially held-out validation |
| `stage4_matrix_comparison/` | Direct and aggregated matrix comparison |
| `publication_Bioinformatics_v4/` | Historical figure-generation inputs |
| `publication_CNS_v2/` | Historical numerical and figure source tables |
| `reference_outputs/Figure1/` | Selected archived outputs for the original composite figure |
| `validation/` | Validation reports |
| `FIGURE_MAPPING.md` | Final main and supplementary figure numbering |
| `REPRODUCTION_RELEASE.md` | Research reproduction guide |
| `LOCAL_INPUT_SHA256.txt` | Prepared input integrity information |
| `audit_release_tables.R` | Verification of archived numerical results |

## Software requirements

The core SpaRobustR package requires R >= 4.3.0 and dbscan. Research workflows may require readxl, arrow, Matrix, ggplot2, scales and other dependencies specified in individual scripts. Optional Python verification scripts and the PowerShell extraction utility are research utilities, not dependencies of the core R package.

## Public datasets

### Breast cancer Xenium

Source: https://zenodo.org/records/10076046.

Obtain the following files and place them in `day2_data/`:

| File | Recorded MD5 |
|---|---|
| `xe1_cells.csv.gz` | `5bbac58bb5edd91bc577603587b6d04e` |
| `Cell_Barcode_Type_Matrices.xlsx` | `2291b8fe67c0cef5cd1ee0d70559ad75` |

The analysis uses the supervised worksheet `Xenium R1 Fig1-5 (supervised)` and exact cell-ID matching. Prepared inputs are `day2_data/xenium_r1_cells.csv` and `day2_data/xenium_r1_ROI.csv`; see the [reproduction guide](REPRODUCTION_RELEASE.md) for preparation details.

### STHELAR lung cancer Xenium

Data accession: https://doi.org/10.6019/S-BIAD2146.

Paired annotation metadata: https://huggingface.co/datasets/FelicieGS/STHELAR_40x/tree/main/cell_metadata.

The analysis uses lung_s1 from the matching SpatialData release. Required prepared files:

- `day6_data/lung_s1_STHELAR_cells.csv.gz`
- `day6_data/lung_s1_cell_metadata.parquet` (or validated CSV representation)

The coordinate table requires `cell_id`, `x_centroid`, `y_centroid` and optionally `sthelar_final_label`. Cell identifiers and coordinates correspond to the original STHELAR cell-level table. Raw Xenium identifiers are not interchangeable by assumption. Exact cell-ID matching is required. The extraction utility retrieves Zarr components; array decoding into the coordinate CSV is a separate preprocessing operation.

Original datasets are not distributed with the core package. See [data licensing](../DATA_LICENSE.md) and [input checksums](LOCAL_INPUT_SHA256.txt).

## Analysis scripts

| Script | Purpose |
|---|---|
| `00_test_math.R` | Mathematical validation |
| `01_pilot.R` | Simulated spatial analysis |
| `02_prepare_janesick.R` | Breast cancer data preparation |
| `03_analytic_frontier.R` | Analytical breakdown analysis |
| `04_test_frontier.R` | Breakdown algorithm tests |
| `05_day3_frontier_fast.R` | Efficient breakdown calculations |
| `06_day4_benchmark.R` | Monte Carlo and runtime benchmarks |
| `07_day5_value_validation.R` | Directional sensitivity analysis |
| `08_day6_external_validation.R` | External annotation validation |
| `09_day6_extract_STHELAR.ps1` | STHELAR component extraction |
| `09_day7_validation_audit.R` | Spatially held-out validation |
| `10_stage2_regression.R` | Package regression testing |
| `12_stage4_matrix_comparison.R` | Direct and aggregated matrix comparison |
| `16_SpaRobustR_Bioinformatics_style.R` | Historical figure preparation |
| `17_SpaRobustR_Bioinformatics_v5.R` | Manuscript figure components |
| `audit_release_tables.R` | Archived result verification |

## Research workflow with prepared inputs

Run from `analysis/` in a clean local copy after preparing required inputs and dependencies. Historical scripts can require additional local inputs and can overwrite existing output files.

```bash
Rscript 00_test_math.R
Rscript 04_test_frontier.R
Rscript 01_pilot.R
Rscript 02_prepare_janesick.R
Rscript 03_analytic_frontier.R day2_data/xenium_r1_ROI.csv 35 day2_results
Rscript 05_day3_frontier_fast.R
Rscript 06_day4_benchmark.R
Rscript 07_day5_value_validation.R
Rscript 08_day6_external_validation.R day6_data/lung_s1_STHELAR_cells.csv.gz day6_data/lung_s1_cell_metadata.parquet
Rscript 09_day7_validation_audit.R day6_data/lung_s1_STHELAR_cells.csv.gz day6_data/lung_s1_cell_metadata.parquet
```

See [REPRODUCTION_RELEASE.md](REPRODUCTION_RELEASE.md) for matrix comparison and figure-component generation, input requirements and the scope of these workflows.

## Verification of archived results

From `analysis/`:

```bash
Rscript audit_release_tables.R
```

The recorded repository audit verified availability of 15 required files. The archived-table script checked denominators, failure counts, regional disagreement and MAE gain, and pooled MAE reduction. The principal manuscript results are:

- 10 effect failures among 416 eligible directional pair-scenario combinations; zero support failures.
- 9.31% source-cell relabelling and 1.91% expected global label change for the highlighted breast cancer association.
- 380 eligible region-pair observations across 41 spatially held-out lung regions.
- Lower MAE in 36 of 41 regions and a 20.17% reduction in pooled MAE relative to the source-rate-matched baseline.

The audit checks archived tables rather than rerunning the original models. See [validation reports](validation/).

## Main and supplementary figures

The submitted manuscript contains two main figures and Supplementary Figures S1–S5:

| Figure | Content |
|---|---|
| Figure 1 | Analytical framework |
| Figure 2A–C | Breast cancer directional sensitivity |
| Figure 2D–F | Lung cancer empirical annotation validation |
| S1 | Numerical accuracy and computational efficiency |
| S2A–D | Direction-specific sensitivity landscape |
| S3 | Empirical annotation transitions |
| S4 | Spatially held-out lung validation results |
| S5 | Model assumptions and parameter sensitivity |

The finalized supplementary document also contains the mathematical derivations, methods and numerical tables. [FIGURE_MAPPING.md](FIGURE_MAPPING.md) links the final numbering to historical source evidence and plotting identifiers. The mapping documents the submitted materials; not every assembled figure or source file is bundled with the public archive.

## Reproducibility scope and limitations

The authors confirm that the analyses can be reproduced from the original datasets using the research workflow. The public archive includes selected analysis scripts, derived results and instructions. Original datasets and additional preprocessing inputs are acquired separately. The documented release audits verify software retrieval, installation, functionality and archived numerical results; independent end-to-end raw-data reproduction and pixel-identical assembly of the submitted figures are outside their scope.

The breast benchmark ROI overlaps the full tissue section. Empirical lung validation uses spatial hold-out within one tissue section, rather than independent patients. Alternative annotations are not biological ground truth. The historical analysis scripts include development-stage implementations and should be distinguished from the installed public package API.

## Authors and contact

- Wenjuan Kang (primary editorial contact): kwj518@163.com; ORCID: https://orcid.org/0000-0002-9727-5005.
- Jiajian Hu: mdrhu019@163.com.

Both authors are corresponding authors and affiliated with:

1. Department of Radiation Oncology, National Cancer Center/National Clinical Research Center for Cancer/Cancer Hospital, Chinese Academy of Medical Sciences (CAMS) and Peking Union Medical College (PUMC), Beijing 100021, China.
2. State Key Laboratory of Molecular Oncology, National Cancer Center/National Clinical Research Center for Cancer/Cancer Hospital, Chinese Academy of Medical Sciences (CAMS) and Peking Union Medical College (PUMC), Beijing 100021, China.

## Funding

Natural Science Foundation of Beijing Municipality (grant number 7254409; principal investigator: Wenjuan Kang).
