
# SpaRobustR v0.1.0 Release Checklist

## Release status

**Publicly released and archived on Zenodo.**

| Item | Information |
|---|---|
| Software | SpaRobustR |
| Version | v0.1.0 |
| Release date | 11 December 2026 |
| Release commit | bac69ed5eda416f1de8dada40ed7a0fe142859c4 |
| Repository visibility | Public |
| License | MIT |
| Version control system | Git |
| Programming language | R |
| Minimum R version | 4.3.0 |
| Core external dependency | dbscan |
| Version DOI | 10.5281/zenodo.25077680 |
| Concept DOI | 10.5281/zenodo.25077679 |

- [GitHub repository](https://github.com/WenjuanKang/SpaRobustR)
- [GitHub release v0.1.0](https://github.com/WenjuanKang/SpaRobustR/releases/tag/v0.1.0)
- [Fixed release source code](https://github.com/WenjuanKang/SpaRobustR/tree/v0.1.0)
- [Zenodo version archive](https://doi.org/10.5281/zenodo.25077680)
- [Zenodo concept record](https://doi.org/10.5281/zenodo.25077679)

## Manuscript information

- Title: Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR
- Target journal: SoftwareX
- Article type: Original Software Publication
- Authors: Wenjuan Kang and Jiajian Hu
- First author: Wenjuan Kang
- Corresponding authors: Wenjuan Kang and Jiajian Hu
- Primary software maintainer: Wenjuan Kang
- Software co-maintainer: Jiajian Hu

## Software development

- [x] Core analytical propagation implemented.
- [x] Directional and uniform breakdown analysis implemented.
- [x] Empirical transition-matrix estimation implemented.
- [x] Spatial association prediction implemented.
- [x] Core mathematical tests passed.
- [x] Regression against 72,390 ROI records passed.
- [x] Original R CMD check completed successfully.
- [x] GitHub Actions workflow #4 passed on Ubuntu, Windows and macOS 15 Intel.
- [x] GitHub Actions workflow #11 passed on Ubuntu, Windows and macOS 15 ARM64.
- [x] CI concurrency and macOS runner configuration optimized.
- [x] Function documentation completed.
- [x] Clean installation from a downloaded repository snapshot completed.
- [x] Initial software and citation validation passed (10/10).
- [x] R CMD check on the released commit passed in GitHub Actions workflow #23.
- [x] Exact public release commit verified.
- [x] Public release source installation completed.
- [x] Installed package version 0.1.0 verified.
- [x] All six exported software functions verified.
- [x] Spatial simulation successfully tested.
- [x] Spatial graph preparation successfully tested.
- [x] Uniform transition matrix successfully tested.
- [x] Spatial association prediction successfully tested.
- [x] Empirical transition estimation successfully tested.
- [x] Directional breakdown analysis successfully tested.
- [x] Final public release validation passed (11/11).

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
- [x] Co-corresponding authors confirmed.
- [x] Primary software maintainer confirmed.
- [x] Software co-maintainer documented.
- [x] Author contact information updated.
- [x] ORCID information added for Wenjuan Kang.
- [x] Funding information confirmed: grant 7254409.
- [x] DESCRIPTION updated.
- [x] CITATION.cff prepared.
- [x] Initial CITATION.cff schema validation passed.
- [x] MIT license files prepared.
- [x] NEWS.md added.
- [x] Official release date added to citation metadata.
- [x] Version DOI added to citation metadata.
- [x] Concept DOI added to citation metadata.
- [x] Final CITATION.cff schema validation passed.
- [x] Final citation metadata verified against the Zenodo record.
- [ ] Record final confirmation of contributor consent and institutional release permissions.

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
- [x] DATA_LICENSE.md added.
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
- [x] Software functionality validation report generated.
- [x] Exported function verification report generated.
- [x] Initial software and citation validation report generated.
- [x] Final citation validation report generated.
- [x] Public release validation report generated.
- [ ] Confirm all seven validation reports are available in analysis/validation/.
- [ ] Complete and verify the STHELAR Zarr-to-CSV preprocessing workflow.
- [ ] Verify complete manuscript figure reproduction from raw data.
- [ ] Finalize supplementary analysis materials.
- [ ] Record final data provenance and redistribution permission checks.

## Repository and archived result audit

Audit date: 11 December 2026.

The repository was downloaded directly from GitHub and extracted into a clean temporary directory.

All 15 required files were present.

The archived numerical verification script completed successfully with exit status 0.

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

The audit verifies the availability of required repository files and the consistency of archived numerical results.

It does not constitute complete reproduction from raw spatial transcriptomics data.

## Initial software installation and functionality validation

Validation date: 11 December 2026.

SpaRobustR v0.1.0 was successfully installed into an isolated temporary R library from a downloaded GitHub repository snapshot.

| Validation item | Status |
|---|---|
| Clean installation | PASS |
| Installed package version | PASS |
| Six exported functions | PASS |
| Spatial simulation | PASS |
| Spatial graph preparation | PASS |
| Uniform transition matrix | PASS |
| Spatial association prediction | PASS |
| Empirical transition estimation | PASS |
| Directional breakdown analysis | PASS |
| CITATION.cff schema validation | PASS |

Overall initial validation: 10/10 checks passed.

## Cross-platform continuous integration

| Platform | Architecture | Workflow | Status |
|---|---|---|---|
| Ubuntu Linux | x86-64 | #4, #11, #23 | PASS |
| Windows | x86-64 | #4, #11, #23 | PASS |
| macOS 15 | Intel x86-64 | #4 | PASS |
| macOS 15 | Apple Silicon ARM64 | #11, #23 | PASS |

Workflow #23 completed successfully for the exact released commit:

`bac69ed5eda416f1de8dada40ed7a0fe142859c4`

All three configured jobs completed successfully.

The macOS runner notice concerned hosted runner capacity and did not indicate package test failure.

Historical CI results refer to their respective repository commits.

See [GitHub Actions](https://github.com/WenjuanKang/SpaRobustR/actions) for continuous integration records.

## Repository security screening

Screening date: 11 December 2026.

### Repository snapshot screening

| Screening item | Result |
|---|---:|
| Repository files | 79 |
| Repository size | 1.72 MB |
| Text files initially screened | 71 |
| Sensitive filenames detected | 0 |
| Recognized credential pattern findings | 0 |
| Files exceeding 25 MB | 0 |
| Unreadable selected text files | 0 |
| Windows path findings after refined screening | 0 |

### Git history screening

Audited commit:

`2c4fe0d0a2082c300cbb18095453075d8c42a96a`

| Screening item | Result |
|---|---:|
| Reachable commits scanned | 23 |
| Unique historical filenames | 79 |
| Sensitive historical filenames detected | 0 |
| Recognized credential pattern findings | 0 |
| Personal path findings | 0 |
| Total screening findings | 0 |

- [x] Current repository snapshot screening completed.
- [x] Sensitive filename screening completed.
- [x] Recognized credential pattern screening completed.
- [x] Refined Windows path screening completed.
- [x] Reachable Git history screening completed.
- [x] No matches detected by the predefined historical screening rules.
- [ ] Record completion of manual review of binary files and historical GitHub Actions logs.

Screening was limited to the specified repository snapshots, reachable commits and predefined patterns.

These results do not establish the absence of every possible sensitive item or cover all subsequent commits.

Detailed security screening reports are retained locally.

## Public release validation

Validation date: 11 December 2026.

Validation environment:

- Windows 10 x64.
- R 4.6.1.
- Git 2.56.1.windows.2.
- dbscan 1.3.0.

The publicly released v0.1.0 tag was cloned from GitHub with credential helpers and interactive authentication disabled.

The retrieved commit matched the official release commit.

The software was installed from source into an isolated temporary R library.

| Validation item | Result | Status |
|---|---|---|
| Public release clone | Successful | PASS |
| Release commit verification | Exact match | PASS |
| Isolated source installation | Successful | PASS |
| Package version verification | 0.1.0 | PASS |
| Exported functions | 6/6 | PASS |
| Spatial simulation | 5,000 cells | PASS |
| Spatial graph preparation | Radius = 35 | PASS |
| Uniform transition matrix | Valid probability matrix | PASS |
| Spatial association prediction | Finite score matrix | PASS |
| Empirical transition estimation | Valid probability matrix | PASS |
| Directional breakdown analysis | Non-empty result table | PASS |

Overall public release validation: 11/11 checks passed.

### Exported software functions

| Function | Status |
|---|---|
| sr_simulate() | PASS |
| sr_prepare() | PASS |
| sr_uniform() | PASS |
| sr_fit_transition() | PASS |
| sr_predict() | PASS |
| sr_frontier() | PASS |

The Rtools availability warning did not prevent successful source installation, loading or functionality testing.

This validation establishes successful public tagged-source retrieval, isolated installation and basic functionality.

It is not a complete raw-data reproduction audit.

## Final citation metadata validation

Validation date: 11 December 2026.

Validation environment:

- R 4.6.1.
- cffr 1.4.3.

Validated main-branch commit:

`c701e294475debcae548bb1c01f8efc7b21a017d`

| Citation metadata | Verified value |
|---|---|
| CFF schema version | 1.2.0 |
| Resource type | software |
| Software version | 0.1.0 |
| Release date | 2026-12-11 |
| Version DOI | 10.5281/zenodo.25077680 |
| Concept DOI | 10.5281/zenodo.25077679 |
| First author | Wenjuan Kang |
| Second author | Jiajian Hu |
| Wenjuan Kang ORCID | 0000-0002-9727-5005 |
| License | MIT |

- Git fetch: PASS.
- CFF schema validation: PASS.
- Citation metadata verification: PASS.

Overall final citation validation: PASS.

The updated citation file is maintained on the main branch without modifying the released v0.1.0 tag.

## Validation reports

The following files document repository availability, numerical verification, software functionality and citation validation.

| Report | Location |
|---|---|
| Repository file check | [Repository_File_Check.csv](analysis/validation/Repository_File_Check.csv) |
| Archived result audit | [SpaRobustR_v0.1.0_Release_Audit.txt](analysis/validation/SpaRobustR_v0.1.0_Release_Audit.txt) |
| Software functionality validation | [Software_Functionality_Validation.csv](analysis/validation/Software_Functionality_Validation.csv) |
| Exported function check | [Exported_Function_Check.csv](analysis/validation/Exported_Function_Check.csv) |
| Initial software validation | [SpaRobustR_Software_Validation.txt](analysis/validation/SpaRobustR_Software_Validation.txt) |
| Final citation validation | [SpaRobustR_Final_CFF_Validation.txt](analysis/validation/SpaRobustR_Final_CFF_Validation.txt) |
| Public release validation | [SpaRobustR_Public_Release_Validation.txt](analysis/validation/SpaRobustR_Public_Release_Validation.txt) |

Reports generated after the initial release are maintained on the main branch.

## Key research validation results

| Validation item | Result |
|---|---|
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
| Pooled MAE reduction versus rate-matched baseline | 20.17% |

The spatial hold-out validation was conducted within one lung tissue section.

Alternative annotations are not assumed to represent biological ground truth.

## Zenodo archival record

- [x] GitHub repository made public.
- [x] Zenodo account connected to GitHub.
- [x] Automatic GitHub release archival enabled.
- [x] GitHub release v0.1.0 published.
- [x] Zenodo software archive created.
- [x] Version DOI obtained.
- [x] Concept DOI obtained.
- [x] Software title verified.
- [x] Author order verified.
- [x] Software version verified.
- [x] Release date verified.
- [x] MIT license verified.
- [x] Open access status verified.
- [x] Archived source ZIP listed in Zenodo.
- [x] Archive MD5 checksum documented.

### Archive information

| Item | Value |
|---|---|
| Resource type | Software |
| Publisher | Zenodo |
| Version | v0.1.0 |
| Publication date | 2026-12-11 |
| Access | Open |
| License | MIT |
| Version DOI | 10.5281/zenodo.25077680 |
| Concept DOI | 10.5281/zenodo.25077679 |
| Archive filename | WenjuanKang/SpaRobustR-v0.1.0.zip |
| Archive size | 598.7 kB |
| Reported archive MD5 | 8000bf72411b2206fc035526468fd4c5 |

The archive size and checksum are recorded from the Zenodo metadata.

The v0.1.0 tag and corresponding archived source code are retained unchanged.

Documentation updates after release are maintained separately on the main branch.

## SoftwareX submission preparation

- [x] Manuscript title finalized.
- [x] SoftwareX selected as the target journal.
- [x] Original Software Publication selected as the article type.
- [x] Main figures reorganized into two figures.
- [x] Software source-code location documented.
- [x] Software installation and usage examples documented.
- [x] Software functionality and limitations documented.
- [x] Archived manuscript statistics verified.
- [x] Software installation independently tested.
- [x] Basic software functionality verified.
- [x] Software citation metadata validated.
- [x] Public software release established.
- [x] Permanent software archive established.
- [x] Version-specific DOI obtained.
- [ ] Finalize the SoftwareX manuscript.
- [ ] Complete the SoftwareX code metadata table.
- [ ] Add the version DOI to the manuscript.
- [ ] Add the fixed-version software availability statement.
- [ ] Finalize supplementary information.
- [ ] Finalize the cover letter.
- [ ] Complete SoftwareX submission.

## Final release checklist

- [x] Repository structure established.
- [x] Package source code and documentation uploaded.
- [x] Software logo added.
- [x] Research analysis materials uploaded.
- [x] Repository file availability audit completed.
- [x] Archived numerical result audit completed.
- [x] Initial clean installation completed.
- [x] Final release commit CI checks completed.
- [x] GitHub release v0.1.0 published.
- [x] Zenodo archival record established.
- [x] Version DOI and concept DOI verified.
- [x] Public release installation completed.
- [x] Public release commit verified.
- [x] All six software functions verified.
- [x] Final citation metadata updated.
- [x] Final CFF schema validation completed.
- [x] Public README updated with release and DOI information.
- [ ] Confirm all validation report links and final documentation changes.
- [ ] Complete remaining research reproduction and permission documentation.
- [ ] Complete SoftwareX submission.

## Release conclusion

SpaRobustR v0.1.0 has been publicly released, archived on Zenodo and successfully installed from its fixed GitHub release tag.

The software has passed mathematical tests, regression tests, cross-platform package checks, archived numerical result verification, installation tests, basic functionality tests and citation schema validation.

The published software version is permanently identifiable through its version-specific DOI.

Complete reproduction of all research figures from the original spatial transcriptomics data remains a separate verification task.

## Recommended software citation

Kang, W., & Hu, J. (2026). SpaRobustR: Robustness of Spatial Cellular Associations to Annotation Uncertainty (Version v0.1.0) [Computer software]. Zenodo. https://doi.org/10.5281/zenodo.25077680

## Authors and contact

### Wenjuan Kang

First author, co-corresponding author and primary software maintainer.

Email: kwj518@163.com

ORCID: https://orcid.org/0000-0002-9727-5005

### Jiajian Hu

Second author, co-corresponding author and software co-maintainer.

Email: mdrhu019@163.com

### Affiliation

Department of Radiation Oncology, Cancer Hospital, Chinese Academy of Medical Sciences, Beijing, China.

## Funding

This work was supported by the Natural Science Foundation of Beijing Municipality (grant number 7254409).

## License

MIT License.

See [LICENSE.md](LICENSE.md) for the full license text.

Third-party materials remain subject to their applicable licenses.
