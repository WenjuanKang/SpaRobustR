# Manuscript reproduction: staged release update

This supplement to `analysis/README.md` preserves the original development
scripts and adds selected archived analysis results and plotting scripts.
This is a candidate update, not a certification of end-to-end reproducibility.
All paths below are relative to `analysis/`. Check redistribution permissions
and remove any non-public material before making the repository public.

## Quick verification of archived results

From the repository root:

```sh
cd analysis
Rscript audit_release_tables.R
```

The audit checks the archived denominator, failure count, region-level gain
and pooled MAE reduction. It does not rerun model fitting.

## Regenerate figure components

Install the plotting dependencies in R:
`install.packages(c("ggplot2", "scales", "dbscan", "Matrix"))`.
`ggrastr` is optional for dense plots. Use ggplot2 >= 3.4.0.
From `analysis/`, run:

```sh
Rscript 17_SpaRobustR_Bioinformatics_v5.R
```

Before the full run, supply the following original inputs locally:

- `day2_data/xenium_r1_cells.csv`
- `publication_Bioinformatics_v4/source_data/F_exact_paired_cells.csv`

They are intentionally excluded from this update pending redistribution review.
Use the exact archived inputs for local verification. SHA256 checksums are
recorded in `LOCAL_INPUT_SHA256.txt`. Do not substitute unrelated coordinate IDs.

For an alternative reconstruction of the paired-cell cache, supply
`day6_data/lung_s1_STHELAR_cells.csv.gz` and
`day6_data/lung_s1_cell_metadata.csv` from the matching source release.
In R, from `analysis/`:

```r
Sys.setenv(SR_FIGURES = "F",
           SR_LUNG_META = "day6_data/lung_s1_cell_metadata.csv")
source("16_SpaRobustR_Bioinformatics_style.R")
```

Run this in a fresh R session without trailing arguments; the archived script
writes the paired-cell cache and v4 figures. The matching and count assertions
must pass. Raw STHELAR Zarr-to-standardized-CSV extraction remains to be
documented and verified. This does not replace that missing step.

Without cell-level input, the A/B/G components can be attempted from archived
aggregate data in a fresh R session:

```r
Sys.setenv(SR_FIGURES = "A,B,G")
source("17_SpaRobustR_Bioinformatics_v5.R")
```

The v5 script writes components to `publication_Bioinformatics_v5/`. Its
historical module names map to the final manuscript as follows:

| Final panel | Historical module |
|---|---|
| A | A: schematic |
| B | B: failure events |
| C | E: breast maps |
| D | E: continuous perturbation curve |
| E | F: reference and SingleR maps |
| F | F: disagreement and gain grids |
| G | G: region error raincloud |

The final assembled manuscript figure may contain manual layout or text
changes. This update reproduces components, not a pixel-identical assembled PDF.
`reference_outputs/Figure1/` contains selected archived output tables, under
their original historical names, for comparison. The final supplementary
figure numbering and scripts have not been established.

## Matrix-equivalence benchmark

Supply `day2_data/xenium_r1_ROI.csv` from the original breast dataset processing
and run `Rscript 12_stage4_matrix_comparison.R` from `analysis/`.
Archived benchmark outputs are in `stage4_matrix_comparison/`; a fresh run will
overwrite those local files. Preserve them first if needed.

## Source data and outstanding steps

- Breast: https://zenodo.org/records/10076046
- STHELAR: https://doi.org/10.6019/S-BIAD2146
- Paired metadata: https://huggingface.co/datasets/FelicieGS/STHELAR_40x

Original archived tables preserve paths used by the plotting scripts.
No raw sequencing archives, cell-level coordinates or metadata, logs,
or final assembled manuscript PDF are included.
The selected tables are not independently cleared for public redistribution.
Before release, verify source licenses, permissions, final supplementary
materials, all preprocessing steps, and a clean-checkout execution.
