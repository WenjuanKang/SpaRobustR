# Data provenance and licensing

## Software license

SpaRobustR software source code is distributed under the MIT License. See [LICENSE.md](LICENSE.md) for the full text. The software license does not replace the licenses or terms governing external datasets and third-party materials.

## Breast cancer Xenium dataset

- Source: XeniumPreprintBreastCancerData.
- Data provider: 10x Genomics.
- Dataset: https://zenodo.org/records/10076046
- Associated publication: Janesick et al., 2023, https://doi.org/10.1038/s41467-023-43458-x
- Dataset license recorded in the project documentation: Creative Commons Attribution 4.0 International (CC BY 4.0).

SpaRobustR uses spatial coordinates and cell-type annotations from the breast cancer Xenium dataset for directional sensitivity analysis.

## STHELAR lung cancer dataset

- Source: STHELAR.
- Associated publication: Giraud-Sauveur et al., 2026.
- Publication DOI: https://doi.org/10.1038/s41597-026-06937-6
- BioStudies accession: S-BIAD2146.
- BioStudies: https://doi.org/10.6019/S-BIAD2146
- Annotation metadata: https://huggingface.co/datasets/FelicieGS/STHELAR_40x
- Hugging Face dataset license recorded in the project documentation: CC BY 4.0.

SpaRobustR uses the lung_s1 tissue section and paired cell-type annotations for spatially held-out validation. The Hugging Face metadata license should not be assumed to govern every file at the BioStudies accession. Consult the applicable terms for the specific external files being accessed or redistributed.

## Derived research outputs and author confirmation

The analysis directory contains numerical summaries and selected data-derived research outputs generated during SpaRobustR development and validation. The authors confirm that reuse and redistribution of the included third-party data-derived materials have been authorized, consistent with the data availability statement in the submitted Supplementary Information (11 December 2026).

This statement records the authors' confirmation, not a separate legal review of every source file. It does not grant additional rights in the original datasets, alter their licenses or establish that every externally available file is eligible for redistribution under the MIT License.

## Raw data availability

The original external spatial transcriptomics datasets are not bundled with the core R package. Obtain required datasets and preprocessing inputs from their respective sources. See [analysis README](analysis/README.md) and [reproduction guide](analysis/REPRODUCTION_RELEASE.md) for preparation and provenance information.

## Attribution and reuse

Creative Commons Attribution 4.0 International: https://creativecommons.org/licenses/by/4.0/.

When reusing externally sourced materials, provide appropriate attribution, include a link to the applicable license and indicate modifications where required. Acknowledge the original data providers when reusing data-derived materials. The MIT software license applies to SpaRobustR software and does not override third-party licensing terms.
