
# SpaRobustR source code

SpaRobustR is implemented as a standard R package.

## Software architecture

| File or directory | Description |
|---|---|
| [R/core.R](R/core.R) | Core mathematical and analytical algorithms |
| [R/api.R](R/api.R) | Public software functions |
| [man/](man/) | Function documentation |
| [tests/](tests/) | Software and mathematical tests |
| [analysis/](analysis/) | Research analysis and reproducibility materials |
| [DESCRIPTION](DESCRIPTION) | Package metadata and dependencies |
| [NAMESPACE](NAMESPACE) | Exported functions |
| [README.md](README.md) | Installation and usage documentation |
| [NEWS.md](NEWS.md) | Version history |
| [CITATION.cff](CITATION.cff) | Software citation metadata |
| [LICENSE.md](LICENSE.md) | MIT license |

## Public software functions

- sr_simulate()
- sr_prepare()
- sr_uniform()
- sr_fit_transition()
- sr_predict()
- sr_frontier()

## Source code organization

The core source code is maintained in the R/ directory
according to standard R package conventions.

The research analysis workflows are maintained separately
in the analysis/ directory.

This organization supports installation, documentation,
automated testing and scientific reproducibility.

## Associated manuscript

Quantifying the robustness of spatial cellular
associations to annotation uncertainty with SpaRobustR.

Wenjuan Kang and Jiajian Hu.
