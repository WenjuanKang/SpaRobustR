
# SpaRobustR v0.1.0 Release Checklist

## Manuscript information

- Title: Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR
- Target journal: SoftwareX
- Article type: Original Software Publication
- Software version: 0.1.0
- Authors: Wenjuan Kang and Jiajian Hu
- First author: Wenjuan Kang
- Corresponding authors: Wenjuan Kang and Jiajian Hu
- License: MIT

## Software development

- [x] Core analytical propagation implemented.
- [x] Directional and uniform breakdown analysis implemented.
- [x] Empirical transition-matrix estimation implemented.
- [x] Spatial association prediction implemented.
- [x] Core mathematical tests passed.
- [x] Regression against 72,390 ROI records passed.
- [x] Original R CMD check completed successfully.
- [x] GitHub Actions workflow #4 passed on Ubuntu, Windows and macOS 15 (Intel).
- [x] GitHub Actions workflow #11 passed on Ubuntu, Windows and macOS 15 (Apple Silicon ARM64).
- [x] CI concurrency and macOS runner configuration optimized.
- [x] Function documentation completed.
- [ ] Repeat package checks on the final release commit.

## Research validation

- [x] Monte Carlo validation completed.
- [x] Direct versus aggregated matrix comparison completed.
- [x] Computational efficiency benchmarking completed.
- [x] Breast cancer directional sensitivity analysis completed.
- [x] STHELAR spatial hold-out validation completed.
- [x] Main Figure 1 finalized: analytical framework.
- [x] Main Figure 2 finalized: illustrative examples and empirical validation.
- [x] Figure 2A denominator and failure counts audited.
- [x] Figure 2C directional breakdown threshold audited.
- [x] Figure 2E MAE gain definition audited.
- [x] Figure 2F pooled performance audited.
- [x] Final manuscript figure mapping documented.
- [ ] Consolidate final supplementary figures and tables.

## Authorship and metadata

- [x] Author order confirmed: Wenjuan Kang, Jiajian Hu.
- [x] First author confirmed: Wenjuan Kang.
- [x] Co-corresponding authors confirmed: Wenjuan Kang and Jiajian Hu.
- [x] Primary software maintainer confirmed: Wenjuan Kang.
- [x] Author contact information updated.
- [x] ORCID information added for Wenjuan Kang.
- [x] Funding information confirmed: grant 7254409.
- [x] DESCRIPTION updated.
- [x] CITATION.cff updated.
- [x] MIT license files prepared.
- [x] NEWS.md added.
- [ ] Validate CITATION.cff against the official schema.
- [ ] Confirm contributor consent and institutional release permissions.

## Research reproducibility

- [x] Historical analysis scripts included.
- [x] Numerical matrix comparison script added.
- [x] Manuscript figure-generation scripts added.
- [x] Archived numerical results uploaded.
- [x] Archived result verification script added.
- [x] Input-file integrity information documented.
- [x] Public dataset sources documented.
- [x] Analysis README updated.
- [x] REPRODUCTION_RELEASE.md added.
- [x] FIGURE_MAPPING.md added.
- [x] SOURCE_CODE.md added.
- [x] Software architecture documented.
- [x] Historical analysis dependencies documented.
- [x] Reproducibility scope and limitations documented.
- [x] Repository downloaded directly from GitHub for verification.
- [x] All 15 required repository files confirmed to be present.
- [x] Archived result audit passed from a clean repository download.
- [x] Figure 2A failure counts verified from archived tables.
- [x] Figure 2E regional MAE improvement verified from archived tables.
- [x] Figure 2F pooled MAE reduction verified from archived tables.
- [x] Repository file availability report generated.
- [x] Archived numerical result audit report generated.
- [x] Validation reports archived in analysis/validation/.
- [ ] Complete and verify the STHELAR Zarr-to-CSV preprocessing workflow.
- [ ] Verify complete manuscript figure reproduction from raw data.
- [ ] Finalize supplementary analysis materials.
- [ ] Verify data provenance and redistribution permissions.
- [ ] Remove private paths, credentials and unnecessary intermediate files.

## Repository and archived result audit

Audit date: 2026-12-11.

The repository was downloaded directly from GitHub and
extracted into a clean temporary directory.

All 15 required files were present. The archived numerical
verification script completed successfully with exit status 0.

### Audit results

| Audit item | Result | Status |
|---|---|---|
| Required repository files | 15/15 | PASS |
| Breast cancer pair-scenario combinations | 416 | PASS |
| Directional effect failures | 10 | PASS |
| Directional support failures | 0 | PASS |
| Spatially held-out regions | 41 | PASS |
| Regions with positive MAE gain | 36/41 | PASS |
| Pooled MAE reduction | 20.1714% | PASS |
| Audit script exit status | 0 | PASS |

Overall archived result audit: PASS.

### Audit reports

- [Repository file check](analysis/validation/Repository_File_Check.csv)
- [Archived result audit report](analysis/validation/SpaRobustR_v0.1.0_Release_Audit.txt)

### Scope

The audit verifies the availability of required repository
files and the consistency of archived numerical results.

It does not constitute complete reproduction from raw
spatial transcriptomics data or an independent R CMD check.

## SoftwareX submission preparation

- [x] Manuscript title finalized.
- [x] SoftwareX selected as the target journal.
- [x] Original Software Publication selected as the article type.
- [x] Main figures reorganized into two figures.
- [x] Software source-code location documented.
- [x] Software installation and usage examples documented.
- [x] Software functionality and limitations documented.
- [x] Archived manuscript statistics verified.
- [ ] Finalize the SoftwareX manuscript.
- [ ] Complete the SoftwareX code metadata table.
- [ ] Finalize supplementary information.
- [ ] Finalize the cover letter.

## Public release

- [x] Repository structure established.
- [x] Package source code and documentation uploaded.
- [x] Software logo added.
- [x] README updated with manuscript and validation information.
- [x] Research analysis materials uploaded.
- [x] Repository file availability audit completed.
- [x] Archived numerical result audit completed.
- [ ] Finalize public README and installation instructions.
- [ ] Review repository files and commit history.
- [ ] Change repository visibility from private to public.
- [ ] Enable Zenodo GitHub integration.
- [ ] Publish GitHub release v0.1.0.
- [ ] Confirm Zenodo archival record and version DOI.
- [ ] Verify public installation from the release tag.
- [ ] Add DOI to README and citation metadata.
- [ ] Update manuscript software availability statement.
- [ ] Complete SoftwareX submission.

## Key validation results

| Validation item | Result |
|---|---|
| Maximum simulated dataset size | 100,000 cells |
| Maximum direct versus aggregated score discrepancy | 1.87e-13 |
| ROI regression records | 72,390 |
| Breast cancer Xenium cells | 167,780 |
| Eligible directional pair-scenario combinations | 416 |
| Directional effect failures | 10 |
| Directional support failures | 0 |
| Selected source-cell breakdown threshold | 9.31% |
| Expected global label change at breakdown | 1.91% |
| Lung cancer cells with valid paired annotations | 160,448 |
| Eligible held-out region-pair observations | 380 |
| Spatially held-out regions | 41 |
| Regions with lower MAE | 36 |
| SpaRobustR pooled MAE | 0.3680 |
| SpaRobustR balanced accuracy | 82.82% |
| Pooled MAE reduction versus rate-matched baseline | 20.17% |
| Repository file availability | 15/15 |
| Archived result audit | PASS |

## Release information

- Version: v0.1.0
- Repository: https://github.com/WenjuanKang/SpaRobustR
- License: MIT
- Release date: Pending
- Zenodo version DOI: Pending

## Contact

Wenjuan Kang: kwj518@163.com

Jiajian Hu: mdrhu019@163.com

Department of Radiation Oncology, Cancer Hospital,
Chinese Academy of Medical Sciences, Beijing, China.

## Funding

Natural Science Foundation of Beijing Municipality
(grant number 7254409).
