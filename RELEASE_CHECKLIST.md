# SpaRobustR v0.1.0 Release Record

## Release status

**Publicly released and archived on Zenodo.** The associated manuscript was submitted to SoftwareX on 11 December 2026.

| Item | Information |
|---|---|
| Software | SpaRobustR |
| Version | v0.1.0 |
| Release date | 11 December 2026 |
| Release commit | `bac69ed5eda416f1de8dada40ed7a0fe142859c4` |
| Repository visibility | Public |
| License | MIT |
| Version control | Git |
| Language | R |
| Minimum R version | 4.3.0 |
| Core external dependency | dbscan |
| Version DOI | [10.5281/zenodo.25077680](https://doi.org/10.5281/zenodo.25077680) |
| Concept DOI | [10.5281/zenodo.25077679](https://doi.org/10.5281/zenodo.25077679) |

[Repository](https://github.com/WenjuanKang/SpaRobustR) · [Release v0.1.0](https://github.com/WenjuanKang/SpaRobustR/releases/tag/v0.1.0) · [Fixed source](https://github.com/WenjuanKang/SpaRobustR/tree/v0.1.0)

## Manuscript information

- Title: Quantifying the robustness of spatial cellular associations to annotation uncertainty with SpaRobustR
- Journal: SoftwareX
- Article type: Original Software Publication
- Authors: Wenjuan Kang and Jiajian Hu
- First author and primary editorial contact: Wenjuan Kang
- Corresponding authors: Wenjuan Kang and Jiajian Hu
- Primary software maintainer: Wenjuan Kang
- Software co-maintainer: Jiajian Hu
- Submission date: 11 December 2026 (author approval confirmed in Editorial Manager).

The software release is independent of the editorial decision on the manuscript. Submission does not imply peer-review acceptance or publication.

## Software development and validation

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
- [x] All six exported functions verified.
- [x] Spatial simulation successfully tested.
- [x] Spatial graph preparation successfully tested.
- [x] Uniform transition matrix successfully tested.
- [x] Spatial association prediction successfully tested.
- [x] Empirical transition estimation successfully tested.
- [x] Directional breakdown analysis successfully tested.
- [x] Final public release validation passed (11/11).

## Research validation and manuscript materials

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
- [x] Supplementary Figures S1–S5 and accompanying tables finalized in the submission materials.
- [x] Supplementary analysis materials finalized for submission.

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
- [x] Official release date and both Zenodo DOIs added to citation metadata.
- [x] Final CITATION.cff schema validation passed.
- [x] Final citation metadata verified against the Zenodo record.
- [x] Contributor consent, final manuscript approval and institutional release permissions confirmed by the authors.

## Research reproducibility

- [x] Historical analysis scripts included as documented.
- [x] Numerical matrix comparison script added.
- [x] Manuscript figure-component scripts added.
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
- [x] All 15 required repository files confirmed to be present in the archived-result audit.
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
- [x] All seven validation reports confirmed available in analysis/validation/.
- [x] Author confirmation of research-workflow reproducibility recorded.
- [x] Author confirmation of reuse and redistribution permissions for included third-party data-derived materials recorded.

### Scope of verification

The authors confirm that the analyses can be reproduced from the original datasets using the research workflow. The public archive contains selected analysis scripts, numerical outputs and instructions. Original datasets and additional preprocessing inputs are obtained separately. STHELAR array decoding into the standardized coordinate table is a separate preprocessing operation. Independent end-to-end execution from raw datasets and pixel-identical regeneration of every assembled manuscript figure are outside the scope of the recorded release audits. See [the reproduction guide](analysis/REPRODUCTION_RELEASE.md) and [data licensing](DATA_LICENSE.md).

## Repository and archived result audit

Audit date: 11 December 2026. The repository was downloaded from GitHub and extracted into a clean temporary directory. The archived numerical verification script returned exit status 0.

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

Overall archived result audit: PASS. This audit verifies repository file availability and consistency of the archived numerical results, rather than rerunning the original models.

## Initial software installation and functionality validation

Validation date: 11 December 2026. SpaRobustR v0.1.0 was successfully installed into an isolated temporary R library from a downloaded GitHub repository snapshot.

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

Workflow #23 passed for the exact released commit `bac69ed5eda416f1de8dada40ed7a0fe142859c4`. All three configured jobs succeeded. The macOS runner notice concerned hosted runner capacity, not package test failure. Post-release workflow #28 also reported success for all three platforms on main (commit abbreviated `3c00de6`). Historical CI results refer to their respective commits. See [GitHub Actions](https://github.com/WenjuanKang/SpaRobustR/actions).

## Repository security screening

Screening date: 11 December 2026.

| Snapshot screening item | Result |
|---|---:|
| Repository files | 79 |
| Repository size | 1.72 MB |
| Text files initially screened | 71 |
| Sensitive filenames detected | 0 |
| Recognized credential pattern findings | 0 |
| Files exceeding 25 MB | 0 |
| Unreadable selected text files | 0 |
| Windows path findings after refined screening | 0 |

Git history screening covered commit `2c4fe0d0a2082c300cbb18095453075d8c42a96a` and its reachable history.

| Historical screening item | Result |
|---|---:|
| Reachable commits scanned | 23 |
| Unique historical filenames | 79 |
| Sensitive historical filenames detected | 0 |
| Recognized credential pattern findings | 0 |
| Personal path findings | 0 |
| Total screening findings | 0 |

- [x] Current repository snapshot screening completed for the audited snapshot.
- [x] Sensitive filename screening completed.
- [x] Recognized credential pattern screening completed.
- [x] Refined Windows path screening completed.
- [x] Reachable Git history screening completed.
- [x] No matches detected by the predefined historical screening rules.

The screening was limited to the specified snapshots, reachable commits and predefined patterns. Exhaustive manual inspection of binary files, historical Actions logs, unreachable objects and subsequent commits is outside the documented screening scope. The results do not establish the absence of every possible sensitive item. Detailed screening reports are retained locally.

## Public release validation

Validation date: 11 December 2026. Environment: Windows 10 x64; R 4.6.1; Git 2.56.1.windows.2; dbscan 1.3.0.

The public v0.1.0 tag was cloned with credential helpers and interactive authentication disabled. Its commit matched the official release commit. The software was installed from source into an isolated temporary R library.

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

| Exported function | Status |
|---|---|
| sr_simulate() | PASS |
| sr_prepare() | PASS |
| sr_uniform() | PASS |
| sr_fit_transition() | PASS |
| sr_predict() | PASS |
| sr_frontier() | PASS |

The Rtools availability warning did not prevent installation, loading or functionality testing. This validation establishes public tagged-source retrieval, isolated installation and basic functionality, rather than raw-data reproduction.

## Final citation metadata validation

Validation date: 11 December 2026. Environment: R 4.6.1; cffr 1.4.3. Validated main-branch commit: `c701e294475debcae548bb1c01f8efc7b21a017d`.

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

Git fetch: PASS. CFF schema validation: PASS. Citation metadata verification: PASS. Overall final citation validation: PASS.

The updated citation file is maintained on main without modifying the released v0.1.0 tag.

## Validation reports

| Report | Location |
|---|---|
| Repository file check | [Repository_File_Check.csv](analysis/validation/Repository_File_Check.csv) |
| Archived result audit | [SpaRobustR_v0.1.0_Release_Audit.txt](analysis/validation/SpaRobustR_v0.1.0_Release_Audit.txt) |
| Software functionality validation | [Software_Functionality_Validation.csv](analysis/validation/Software_Functionality_Validation.csv) |
| Exported function check | [Exported_Function_Check.csv](analysis/validation/Exported_Function_Check.csv) |
| Initial software validation | [SpaRobustR_Software_Validation.txt](analysis/validation/SpaRobustR_Software_Validation.txt) |
| Final citation validation | [SpaRobustR_Final_CFF_Validation.txt](analysis/validation/SpaRobustR_Final_CFF_Validation.txt) |
| Public release validation | [SpaRobustR_Public_Release_Validation.txt](analysis/validation/SpaRobustR_Public_Release_Validation.txt) |

Reports generated after the initial release are maintained on main.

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
| Regions with lower MAE | 36/41 |
| SpaRobustR pooled MAE | 0.3680 |
| Pooled MAE reduction versus rate-matched baseline | 20.17% |

The spatial hold-out validation was conducted within one lung tissue section. Alternative annotations are not biological ground truth.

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
- [x] Archive MD5 checksum documented from Zenodo metadata.

| Archive item | Value |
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

The archive size and checksum are recorded from the Zenodo metadata. The v0.1.0 tag and corresponding archive remain unchanged; post-release documentation is maintained on main.

## SoftwareX submission preparation and submission

- [x] Manuscript title finalized.
- [x] SoftwareX selected as the target journal.
- [x] Original Software Publication selected as the article type.
- [x] Main figures reorganized into two figures.
- [x] Software source-code location documented.
- [x] Software installation and usage examples documented.
- [x] Software functionality and limitations documented.
- [x] Archived manuscript statistics verified.
- [x] Software installation independently tested by the authors in an isolated library.
- [x] Basic software functionality verified.
- [x] Software citation metadata validated.
- [x] Public software release established.
- [x] Permanent software archive established.
- [x] Version-specific DOI obtained.
- [x] SoftwareX manuscript finalized.
- [x] SoftwareX code metadata table completed.
- [x] Version DOI included in the manuscript.
- [x] Fixed-version software availability statement included.
- [x] Supplementary Information finalized.
- [x] Cover Letter finalized.
- [x] Highlights and declaration of interests prepared.
- [x] Author and funding information entered.
- [x] Open access publishing option confirmed.
- [x] SoftwareX submission approved by the submitting author on 11 December 2026.

## Final release checklist

- [x] Repository structure, source code, package documentation and logo established.
- [x] Research analysis materials uploaded as documented.
- [x] Repository availability audit and archived numerical result audit completed.
- [x] Initial clean installation and release-commit CI checks completed.
- [x] GitHub release v0.1.0 and Zenodo archive established.
- [x] Version DOI and concept DOI verified.
- [x] Public release installation, commit and six functions verified.
- [x] Final citation metadata updated and validated.
- [x] Public README updated with release and DOI information.
- [x] All seven validation reports and their links recorded.
- [x] Research reproduction scope and author-confirmed permissions documented.
- [x] Manuscript materials finalized and SoftwareX submission completed.

This checklist records the completed release and submission milestones within the verification scope stated above. It does not certify independent reproduction of every result or exhaustive security or licensing review.

## Recommended software citation

Kang, W., & Hu, J. (2026). SpaRobustR: Robustness of Spatial Cellular Associations to Annotation Uncertainty (Version v0.1.0) [Computer software]. Zenodo. https://doi.org/10.5281/zenodo.25077680

## Authors and contact

- Wenjuan Kang — first author, co-corresponding author and primary maintainer; kwj518@163.com; ORCID: https://orcid.org/0000-0002-9727-5005.
- Jiajian Hu — second author, co-corresponding author and software co-maintainer; mdrhu019@163.com.

Both authors are affiliated with:

1. Department of Radiation Oncology, National Cancer Center/National Clinical Research Center for Cancer/Cancer Hospital, Chinese Academy of Medical Sciences (CAMS) and Peking Union Medical College (PUMC), Beijing 100021, China.
2. State Key Laboratory of Molecular Oncology, National Cancer Center/National Clinical Research Center for Cancer/Cancer Hospital, Chinese Academy of Medical Sciences (CAMS) and Peking Union Medical College (PUMC), Beijing 100021, China.

## Funding

Natural Science Foundation of Beijing Municipality (grant number 7254409; principal investigator: Wenjuan Kang).

## License

MIT License. See [LICENSE.md](LICENSE.md). Third-party materials remain subject to their applicable licenses.
