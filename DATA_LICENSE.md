
# Data provenance and licensing

## Software license

The SpaRobustR software source code is distributed under
the MIT License.

See [LICENSE.md](LICENSE.md) for the full license text.

The software license does not replace the original
licenses or terms governing external datasets.

## Breast cancer Xenium dataset

- Source: XeniumPreprintBreastCancerData.
- Data provider: 10x Genomics.
- Dataset: https://zenodo.org/records/10076046
- Associated publication: Janesick et al.
- Dataset license: Creative Commons Attribution 4.0
  International (CC BY 4.0).

SpaRobustR uses spatial coordinates and cell-type
annotations from the breast cancer Xenium dataset
for directional sensitivity analysis.

## STHELAR lung cancer dataset

- Source: STHELAR.
- Associated publication: Giraud-Sauveur et al., 2026.
- Publication DOI: https://doi.org/10.1038/s41597-026-06937-6
- BioStudies accession: S-BIAD2146.
- BioStudies: https://doi.org/10.6019/S-BIAD2146
- Annotation metadata:
  https://huggingface.co/datasets/FelicieGS/STHELAR_40x
- Hugging Face dataset license: CC BY 4.0.

SpaRobustR uses the lung_s1 tissue section and paired
cell-type annotations for spatially held-out validation.

Users should consult the original repository terms for
the specific external files being accessed or redistributed.

## Derived research outputs

The analysis directory contains numerical summaries
and derived research outputs generated during
SpaRobustR development and validation.

External datasets remain subject to their original
licenses and attribution requirements.

The original data providers should be acknowledged
when reusing data-derived materials.

## Raw data availability

The original external spatial transcriptomics datasets
are not bundled with the core R package.

Users should obtain the required input datasets
from their original public repositories.

See [analysis/README.md](analysis/README.md) for
data preparation and research workflow documentation.

## Attribution and reuse

Creative Commons Attribution 4.0 International:

https://creativecommons.org/licenses/by/4.0/

When reusing externally sourced materials, users should
provide appropriate attribution, include a link to the
applicable license, and indicate modifications where required.

The MIT software license applies to the SpaRobustR
software and does not override third-party data licenses.
