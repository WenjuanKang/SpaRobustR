# Research reproducibility (development snapshot)

The core R package and historical research scripts are separated. The scripts
are the original R experiments used during development except
`02_prepare_janesick.R`, which reconstructs the original preprocessing commands.
This reconstructed script and the new repository layout require a fresh run.
The optional independent Python checks and Windows PowerShell downloader are
archived for transparency; neither is a dependency of SpaRobustR.

## Requirements and data

Use R 4.3.1 or compatible, dbscan; readxl for the breast dataset and arrow for
Parquet (or supply an equivalent CSV). Run scripts from this `analysis/` folder.

- Breast Xenium R1: Zenodo https://zenodo.org/records/10076046 ; place
  `xe1_cells.csv.gz` and `Cell_Barcode_Type_Matrices.xlsx` in `day2_data/`.
  Expected MD5: `5bbac58bb5edd91bc577603587b6d04e` and
  `2291b8fe67c0cef5cd1ee0d70559ad75`, respectively.
- Lung STHELAR: https://doi.org/10.6019/S-BIAD2146 ; use
  `STHELAR/sdata_slides/sdata_lung_s1.zarr.zip` from the same release and
  `lung_s1_cell_metadata.parquet` from
  https://huggingface.co/datasets/FelicieGS/STHELAR_40x/tree/main/cell_metadata .
  Supply `day6_data/lung_s1_STHELAR_cells.csv.gz` with columns
  `cell_id`, `x_centroid`, `y_centroid`, optionally `sthelar_final_label`.
  It must be derived from the cell-level table in that SpatialData object:
  IDs and spatial coordinates must correspond in the original table order.
  The earlier raw 10x coordinate ID system is NOT interchangeable.
  The PowerShell downloader extracts only relevant members of the remote archive.
  The final conversion from extracted STHELAR Zarr arrays to this standardized CSV
  is not yet packaged as a reproducible script; retain and audit that step before
  publishing the paper. Do not infer matches by row number across data releases.
  Exact ID and reference-label agreement were checked for the project.

## Run order

```sh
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
mkdir -p stage2_library
R CMD INSTALL --library=stage2_library ..
Rscript 10_stage2_regression.R
```

Use a fresh working directory or archive previous result files: scripts write their
own output folders. Runtime varies by hardware. The breast ROI overlaps the full
slice; lung validation is leave-one-spatial-region-out in a single external slice,
not independent patients. Alternative annotations are not ground truth.
The historical scripts use original functions rather than the installed API.
Before release, rerun the full workflow and verify dataset permissions, checksums,
figure generation, and software attribution.
