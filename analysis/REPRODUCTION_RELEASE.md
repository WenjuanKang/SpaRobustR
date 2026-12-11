# Research reproduction guide

## Scope and software version

This guide accompanies the SpaRobustR v0.1.0 software release and the manuscript *Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR*. The manuscript was submitted to SoftwareX on 11 December 2026.

- Fixed source: https://github.com/WenjuanKang/SpaRobustR/tree/v0.1.0
- Release commit: `bac69ed5eda416f1de8dada40ed7a0fe142859c4`
- Version DOI: https://doi.org/10.5281/zenodo.25077680

This document describes the original research workflow, public analysis materials and verification of archived numerical results. All paths below are relative to `analysis/` unless otherwise stated. Historical filenames and output directories are retained for compatibility. Post-release documentation is maintained on main; the source archive remains unchanged.

## 1. Verify archived numerical results

From the repository root:

```sh
cd analysis
Rscript audit_release_tables.R
```

The recorded audit on 11 December 2026 verified all 15 required repository files, 10 effect failures among 416 directional pair-scenario combinations, zero support failures, 36 of 41 regions with positive MAE gain and a pooled MAE reduction of 20.1714%. The script completed with exit status 0.

The archived-result audit checks numerical consistency; it does not rerun model fitting. See [validation reports](validation/) for the recorded evidence, including post-release reports on main.

## 2. Obtain and prepare original datasets

### Breast cancer Xenium

Source: [Zenodo record 10076046](https://zenodo.org/records/10076046), associated with Janesick et al. (2023), https://doi.org/10.1038/s41467-023-43458-x.

Obtain `xe1_cells.csv.gz` and `Cell_Barcode_Type_Matrices.xlsx`. The research input preparation matches raw `cell_id` to `Barcode` in the supervised worksheet `Xenium R1 Fig1-5 (supervised)`. Use `x_centroid`, `y_centroid` and `Cluster` as `x`, `y` and `cell_type`, respectively, and set `sample_id = Janesick_Xenium_R1`. Define spatial tiles by `floor(x/1000)` and `floor(y/1000)`; tile `0_0` is the 8,052-cell benchmark ROI. The full section contains 167,780 cells.

The prepared tables are:

- `day2_data/xenium_r1_cells.csv`
- `day2_data/xenium_r1_ROI.csv`

See `02_prepare_janesick.R` for the reconstructed input preparation route and [analysis README](README.md) for raw input checksums. The exact supervised worksheet merge defines the input used for the manuscript analysis.

### STHELAR lung cancer Xenium

Sources:

- [BioStudies S-BIAD2146](https://doi.org/10.6019/S-BIAD2146)
- [STHELAR paired annotation metadata](https://huggingface.co/datasets/FelicieGS/STHELAR_40x)
- [Associated publication](https://doi.org/10.1038/s41597-026-06937-6)

Use the matching SpatialData object `sdata_lung_s1.zarr.zip`. Cell identifiers and coordinates are obtained from `table_cells/obs` and `table_cells/obsm/spatial`. The PowerShell utility `09_day6_extract_STHELAR.ps1` extracts these components using HTTP range requests. Decoding the extracted arrays into the standardized coordinate CSV is a separate preprocessing operation in the authors' research workflow. The extraction utility is not a complete automated Zarr-to-CSV converter.

Prepare the following files:

- `day6_data/lung_s1_STHELAR_cells.csv.gz`
- `day6_data/lung_s1_cell_metadata.parquet` (or its validated CSV representation)

The coordinate table uses `cell_id`, `x_centroid`, `y_centroid` and optionally `sthelar_final_label`. Pair coordinates and the reference and SingleR annotations by exact cell identifiers within the same data release. Do not substitute unrelated raw Xenium identifiers. The research workflow retained 160,448 valid paired cells after filtering.

### Input integrity and licensing

Prepared input SHA256 checksums are listed in [LOCAL_INPUT_SHA256.txt](LOCAL_INPUT_SHA256.txt). Original datasets and selected cell-level inputs are obtained separately and are not bundled with the core package. Reuse is governed by the applicable source terms; see [DATA_LICENSE.md](../DATA_LICENSE.md).

## 3. Run the research workflows with prepared inputs

Use a clean local copy of the repository to avoid overwriting archived output files. The core package requires R >= 4.3.0 and dbscan. Research scripts can require Matrix, readxl, arrow, ggplot2, scales and other dependencies specified in the scripts.

| Stage | Commands or script |
|---|---|
| Mathematical checks | `Rscript 00_test_math.R`; `Rscript 04_test_frontier.R` |
| Simulated spatial analysis | `Rscript 01_pilot.R` |
| Breast data preparation | `Rscript 02_prepare_janesick.R` |
| ROI frontier | `Rscript 03_analytic_frontier.R day2_data/xenium_r1_ROI.csv 35 day2_results` |
| Vectorised regression | `Rscript 05_day3_frontier_fast.R` |
| Monte Carlo benchmark | `Rscript 06_day4_benchmark.R` |
| Breast directional analysis and stress test | `Rscript 07_day5_value_validation.R` |
| Lung annotation comparison | `Rscript 08_day6_external_validation.R day6_data/lung_s1_STHELAR_cells.csv.gz day6_data/lung_s1_cell_metadata.parquet` |
| Lung spatial hold-out | `Rscript 09_day7_validation_audit.R day6_data/lung_s1_STHELAR_cells.csv.gz day6_data/lung_s1_cell_metadata.parquet` |
| Package regression | `10_stage2_regression.R` (historical local inputs) |
| Direct matrix baseline | `Rscript 12_stage4_matrix_comparison.R` |

The historical workflows are separate from the installed public package API. Follow the input and dependency requirements of each script. Local development-stage inputs may be needed for historical regression runs. For the matrix-equivalence benchmark, supply `day2_data/xenium_r1_ROI.csv`; output files in `stage4_matrix_comparison/` can be overwritten by a new run.

## 4. Regenerate figure components

Install plotting dependencies as needed:

```r
install.packages(c("ggplot2", "scales", "dbscan", "Matrix"))
```

Use ggplot2 >= 3.4.0. `ggrastr` is optional for dense plots.

The historical v5 figure script uses original module identifiers. For full component generation, provide:

- `day2_data/xenium_r1_cells.csv`
- `publication_Bioinformatics_v4/source_data/F_exact_paired_cells.csv`

Run from `analysis/`:

```sh
Rscript 17_SpaRobustR_Bioinformatics_v5.R
```

For reconstruction of the paired-cell cache using prepared coordinates and validated CSV metadata, use `day6_data/lung_s1_STHELAR_cells.csv.gz` and `day6_data/lung_s1_cell_metadata.csv`. In a fresh R session started in `analysis/`:

```r
Sys.setenv(SR_FIGURES = "F",
           SR_LUNG_META = "day6_data/lung_s1_cell_metadata.csv")
source("16_SpaRobustR_Bioinformatics_style.R")
```

This historical script writes the paired-cell cache and v4 figure components. Cell matching and count assertions must pass. It operates on prepared coordinates and does not perform the original Zarr decoding.

For selected components that use archived aggregates, the following historical module selection can be used in a fresh R session, subject to the script's input requirements:

```r
Sys.setenv(SR_FIGURES = "A,B,G")
source("17_SpaRobustR_Bioinformatics_v5.R")
```

The v5 script writes to `publication_Bioinformatics_v5/`. The mapping to the final manuscript is:

| Final manuscript panel | Historical plotting module |
|---|---|
| Figure 1 | A: schematic |
| Figure 2A | B: failure events |
| Figure 2B | E: breast maps |
| Figure 2C | E: continuous perturbation curves |
| Figure 2D | F: reference and SingleR maps |
| Figure 2E | F: disagreement and gain grids |
| Figure 2F | G: region error raincloud |

`reference_outputs/Figure1/` contains selected archived output tables from the original composite figure. Final figures include layout and text assembly in addition to generated components; these scripts are not a pixel-identical assembly pipeline for the submitted PDFs.

## 5. Supplementary figures and tables

The final Supplementary Information contains Figures S1–S5, with S2C and S2D presenting the complete directional landscape in two parts. It documents the mathematical derivation, software tests, empirical analyses, parameter sensitivity and reproduction procedures. See [FIGURE_MAPPING.md](FIGURE_MAPPING.md) for the corresponding archived numerical evidence and historical figure modules. The final numbering refers to the submitted manuscript and supplement, not the filenames of the historical composite figures.

## 6. Verification scope

The authors confirm that the analyses can be reproduced from the original datasets using their research workflow. The public release provides the software source, selected research scripts, archived numerical results and reproduction instructions. Original datasets and additional preprocessing inputs are acquired separately. The recorded software checks and archived numerical audit are distinct from independent end-to-end execution of the raw-data workflow. Complete raw-data execution and pixel-identical figure assembly are outside the scope of those audits.

The breast benchmark ROI overlaps the full breast section. Lung validation uses spatially held-out regions of one tissue section. Reference and SingleR annotations are alternative labelling schemes, not biological ground truth.

See [analysis README](README.md), [release record](../RELEASE_CHECKLIST.md) and [data licensing](../DATA_LICENSE.md).
