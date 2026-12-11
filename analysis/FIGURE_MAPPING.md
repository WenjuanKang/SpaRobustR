
# Manuscript figure mapping

## Associated manuscript

**Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR**

Authors: Wenjuan Kang and Jiajian Hu.

Target journal: SoftwareX.

## Figure 1. Analytical framework

Overview of the SpaRobustR analytical framework:

- Fixed spatial graph construction.
- Cell-type label perturbation.
- Analytical propagation of expected edge counts.
- Scenario-specific breakdown threshold estimation.

Figure 1 corresponds to panel A of the original composite figure.

## Figure 2. Illustrative examples and empirical validation

| Final panel | Original panel | Description |
|---|---|---|
| Figure 2A | Figure 1B | Directional breakdown thresholds |
| Figure 2B | Figure 1C | Breast cancer spatial distributions |
| Figure 2C | Figure 1D | Directional and uniform perturbation curves |
| Figure 2D | Figure 1E | Reference and SingleR annotation maps |
| Figure 2E | Figure 1F | Local annotation disagreement and MAE gain |
| Figure 2F | Figure 1G | Spatially held-out prediction performance |

## Key numerical results

| Panel | Result |
|---|---|
| Figure 2A | 10 effect failures among 416 eligible pair-scenario combinations |
| Figure 2C | 9.31% source-cell relabelling, corresponding to 1.91% expected global label change |
| Figure 2E | Lower MAE in 36 of 41 held-out regions |
| Figure 2F | 20.17% lower pooled MAE relative to the source-rate-matched baseline |

## Historical analysis files

Historical script names and output directories are retained to preserve their original dependencies.

The directory `reference_outputs/Figure1/` refers to the original composite figure, not the revised manuscript Figure 1 alone.

The separation of the original composite figure into two manuscript figures does not change the underlying analyses, datasets or numerical results.

## Reproducibility

See [REPRODUCTION_RELEASE.md](REPRODUCTION_RELEASE.md) for additional information on analysis scripts, archived numerical results and remaining preprocessing requirements.
