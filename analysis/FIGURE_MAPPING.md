# Manuscript and supplementary figure mapping

## Associated manuscript

**Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR**

Authors: Wenjuan Kang and Jiajian Hu. Submitted to SoftwareX on 11 December 2026. Software version v0.1.0, archived at https://doi.org/10.5281/zenodo.25077680.

## Figure 1. Analytical framework

Figure 1 illustrates fixed graph construction, cell-type label perturbation, analytical propagation of expected edge counts and scenario-specific breakdown thresholds. It corresponds to panel A of the original composite figure. The mathematical and implementation sources are `R/core.R` and `R/api.R` at the repository root.

## Figure 2. Illustrative examples and empirical validation

| Final panel | Original composite panel | Description | Historical plotting module |
|---|---|---|---|
| Figure 2A | Figure 1B | Directional breakdown thresholds | B |
| Figure 2B | Figure 1C | Breast cancer spatial distributions | E |
| Figure 2C | Figure 1D | Directional and uniform perturbation curves | E |
| Figure 2D | Figure 1E | Reference and SingleR annotation maps | F |
| Figure 2E | Figure 1F | Local annotation disagreement and MAE gain | F |
| Figure 2F | Figure 1G | Spatially held-out prediction performance | G |

### Key numerical results

| Panel | Result |
|---|---|
| Figure 2A | 10 effect failures among 416 eligible pair-scenario combinations; zero support failures |
| Figure 2C | 9.31% source-cell relabelling, corresponding to 1.91% expected global label change |
| Figure 2E | Lower MAE in 36 of 41 held-out regions |
| Figure 2F | 20.17% lower pooled MAE relative to the source-rate-matched baseline |

### Primary source evidence

- Figure 2A–C: `day5_results/relative_frontiers.csv` and `day5_results/scenario_comparisons.csv`; historical v5 `B_all_failure_events`, `E_exact_frontier`, `E_continuous_curves`, `E_ROI_bounds`.
- Figure 2D–F: Day 6 annotation and matching QC, Day 7 shared-label association and summary tables; historical v5 `F_selected_ROI`, `F_41_region_disagreement_and_gain`, `G_region_errors`, `G_pooled_performance`.

Selected archived tables are stored in `reference_outputs/Figure1/` under their historical names.

## Supplementary Figures S1–S5

The following mapping follows Section 9.3 of the final submitted Supplementary Information (page 28).

| Figure | Content | Primary numerical evidence and historical figure sources |
|---|---|---|
| S1 | Numerical accuracy and computational efficiency | Day 3–4 numerical logs; `stage4_matrix_comparison/matrix_equivalence.csv`, `matrix_timing.csv`; historical CNS v2 C1/C2/D1/D2 |
| S2A–B | Direction-specific sensitivity and failed/evaluated combinations | Day 5 `relative_frontiers.csv`, `scenario_comparisons.csv`; historical CNS v2 B1 and v4 `B_direction_denominators` |
| S2C–D | Complete sensitivity landscape, 133 evaluated pairs | Full S2 source table, split into pairs 1–67 (C) and 68–133 (D); same Day 5 results |
| S3 | Empirical annotation transitions and row-normalized frequencies | `day6_results/annotation_cross_tab.csv`; historical CNS v2 `F1_annotation_alluvial`, `F1b_transition_probability` |
| S4 | Spatially held-out lung validation results | Day 7 shared-label associations and pooled/region results; historical CNS v2 F3/F4/F5/F6 and v5 ECDF |
| S5 | Model assumptions and parameter sensitivity | `day5_results/value_summary.csv`, `day7_results/summary_pooled.csv`; historical CNS v2 `S2_model_misspecification`, `S3_parameter_sensitivity` |

The final Supplementary Information also records the mathematical derivations, software checks, dataset preparation and numerical tables. Historical source identifiers in this mapping are traceability references; they do not imply that every historical file or final assembled figure is included in the public archive.

## Historical analysis files and reproduction

The directory `reference_outputs/Figure1/` refers to the original composite figure, not the final manuscript Figure 1 alone. Historical script names and output directories are retained to preserve their original dependencies. Separating the original composite into two manuscript figures does not change the underlying analyses, datasets or numerical results.

See [REPRODUCTION_RELEASE.md](REPRODUCTION_RELEASE.md) for prepared inputs, analysis scripts, figure-component generation and verification scope. Final figure assembly includes layout and text preparation; component generation does not constitute pixel-identical reproduction of the assembled manuscript PDFs.
