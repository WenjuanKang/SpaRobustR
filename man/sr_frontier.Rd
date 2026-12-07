\name{sr_frontier}
\alias{sr_frontier}
\title{sr frontier}
\usage{
sr_frontier(base, max_error = 0.2, delta = 0.25,
  min_expected = 20, eps = 0.5, directions = NULL,
  include_uniform = TRUE, retained_fraction = 0, min_cells = 0)
}
\arguments{
  \item{base}{An sr_base object.}
  \item{max_error}{Maximum expected global label-change fraction.}
  \item{delta}{Minimum absolute score in the original direction.}
  \item{min_expected}{Minimum expected edge count (directed convention).}
  \item{eps}{Positive pseudocount.}
  \item{directions}{Optional data frame with from and to label names. NULL evaluates all ordered distinct pairs.}
  \item{include_uniform}{Include uniform label-change scenario.}
  \item{retained_fraction}{Fraction of original absolute effect to retain, from 0 to 1. Cutoff is the maximum of delta and this fraction times the original absolute score.}
  \item{min_cells}{Minimum reference abundance of each evaluated label.}
}
\description{Find the first scenario-specific boundary where the mean-count effect or edge support falls strictly below the chosen threshold. NA with right_censored means no failure detected within domain_max. NA with baseline_ineligible indicates that the starting association fails eligibility. The global fraction is bounded by each scenario's feasible domain. These are sensitivity thresholds, not estimated true error rates, p values or confidence bounds.}
\value{Data frame of pairwise effects, separate effect/support failures, first failure, status, feasible domain, endpoint scores and source-rate quantities.}
\examples{
b <- sr_prepare(sr_simulate(500), 80)
head(sr_frontier(b))
}
