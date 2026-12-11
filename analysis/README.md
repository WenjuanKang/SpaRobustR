
# SpaRobustR: Research reproducibility

## Associated manuscript

**Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR**

Wenjuan Kang and Jiajian Hu.

Software version: 0.1.0.

## Overview

This directory contains the research analysis scripts, numerical validation results, figure-generation workflows and archived source data associated with SpaRobustR.

The research analysis workflows are maintained separately from the core R package.

Historical filenames and directory names are retained to preserve existing analysis dependencies.

## Directory structure

| Directory or file | Description |
|---|---|
| `day4_results/` | Monte Carlo validation and computational benchmarks |
| `day5_results/` | Breast cancer directional sensitivity analysis |
| `day6_results/` | External annotation comparison |
| `day7_results/` | Spatially held-out validation |
| `stage4_matrix_comparison/` | Direct and aggregated matrix comparison |
| `publication_Bioinformatics_v4/` | Historical figure-generation inputs |
| `publication_CNS_v2/` | Historical continuous sensitivity curves |
| `reference_outputs/Figure1/` | Archived outputs for the original composite figure |
| `FIGURE_MAPPING.md` | Final manuscript figure numbering |
| `REPRODUCTION_RELEASE.md` | Additional reproducibility documentation |
| `LOCAL_INPUT_SHA256.txt` | Input-file integrity information |
| `audit_release_tables.R` | Verification of archived numerical results |

## Software requirements

The core SpaRobustR package requires:

- R >= 4.3.0
- dbscan

Research analysis and figure-generation workflows may require additional R packages, including readxl, arrow and plotting dependencies specified in individual scripts.

The optional Python verification scripts and PowerShell downloader are research utilities rather than dependencies of the core R package.

## Public datasets

### Breast cancer Xenium

Source:

https://zenodo.org/records/10076046

Required input files:

- `xe1_cells.csv.gz`
- `Cell_Barcode_Type_Matrices.xlsx`

Place these files in `day2_data/`.

Expected MD5 checksums:

| File | MD5 |
|---|---|
| xe1_cells.csv.gz | 5bbac58bb5edd91bc577603587b6d04e |
| Cell_Barcode_Type_Matrices.xlsx | 2291b8fe67c0cef5cd1ee0d70559ad75 |

### STHELAR lung cancer Xenium

Data accession:

https://doi.org/10.6019/S-BIAD2146

Paired annotation metadata:

https://huggingface.co/datasets/FelicieGS/STHELAR_40x/tree/main/cell_metadata

The validation uses the lung_s1 tissue section.

Required standardized input files:

- `day6_data/lung_s1_STHELAR_cells.csv.gz`
- `day6_data/lung_s1_cell_metadata.parquet`

The standardized coordinate table requires:

- cell_id
- x_centroid
- y_centroid
- sthelar_final_label (optional)

Cell identifiers and spatial coordinates must correspond to the cell-level table of the original STHELAR SpatialData object.

Raw Xenium identifiers must not be assumed to be interchangeable with STHELAR identifiers.

Exact cell-ID matching is required.

Raw external datasets are not distributed with this repository.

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
| `09_day6_extract_STHELAR.ps1` | STHELAR data extraction |
| `09_day7_validation_audit.R` | Spatially held-out validation |
| `10_stage2_regression.R` | Package regression testing |
| `12_stage4_matrix_comparison.R` | Direct and aggregated matrix comparison |
| `16_SpaRobustR_Bioinformatics_style.R` | Historical figure preparation |
| `17_SpaRobustR_Bioinformatics_v5.R` | Manuscript figure components |
| `audit_release_tables.R` | Archived result verification |

## Historical research workflow

Run the scripts from the `analysis/` directory after preparing the required input files.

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

Additional matrix comparison and figure-generation scripts are provided with the manuscript analysis materials.

See [REPRODUCTION_RELEASE.md](REPRODUCTION_RELEASE.md) for script dependencies and input requirements.

## Verification of archived results

From the analysis directory, run:

```bash
Rscript audit_release_tables.R
```

This script checks key numerical results against the archived tables.

The principal manuscript results include:

- 10 directional effect failures among 416 eligible pair-scenario combinations.
- 9.31% source-cell relabelling and 1.91% expected global label change for the selected breast cancer association.
- 380 eligible region-pair observations across 41 held-out lung cancer regions.
- Lower MAE in 36 of 41 held-out regions.
- A 20.17% reduction in pooled MAE relative to the source-rate-matched baseline.

## Manuscript figures

The SoftwareX manuscript contains two main figures.

- Figure 1: Analytical framework of SpaRobustR.
- Figure 2: Directional sensitivity and empirical validation.

See [FIGURE_MAPPING.md](FIGURE_MAPPING.md) for the mapping between final manuscript panels and historical analysis files.

## Reproducibility status and limitations

Archived numerical results are provided to facilitate result verification.

Complete regeneration of the figures requires the external spatial datasets and their associated preprocessing steps.

The breast cancer pilot ROI overlaps the full tissue section.

The empirical lung cancer validation uses spatially held-out regions within one tissue section, rather than independent patients.

Alternative annotations are not biological ground truth.

The historical research scripts include development-stage implementations and should be distinguished from the installed package API.

The STHELAR Zarr-to-CSV conversion and complete clean-checkout reproduction require final verification.

## Authors and contact

Wenjuan Kang and Jiajian Hu.

Department of Radiation Oncology, Cancer Hospital, Chinese Academy of Medical Sciences, Beijing, China.

Corresponding authors:

- Wenjuan Kang: kwj518@163.com
- Jiajian Hu: mdrhu019@163.com

## Funding

Natural Science Foundation of Beijing Municipality (grant number 7254409).
