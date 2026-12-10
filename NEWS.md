
# SpaRobustR 0.1.0

## Initial version

- Introduces an analytical framework for quantifying the robustness of spatial cellular associations to annotation uncertainty.
- Implements fixed-radius spatial graph construction and edge-count aggregation.
- Supports analytical propagation of cell-type transition probabilities.
- Supports uniform and directional annotation perturbations.
- Implements scenario-specific effect and expected-count support breakdown thresholds.
- Supports absolute and relative effect-retention criteria.
- Provides empirical transition-matrix estimation from paired annotations.
- Supports alternative-annotation spatial association prediction.
- Includes simulated examples, mathematical tests and research validation workflows.

## Main functions

- `sr_simulate()`
- `sr_prepare()`
- `sr_uniform()`
- `sr_fit_transition()`
- `sr_predict()`
- `sr_frontier()`
