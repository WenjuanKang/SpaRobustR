\name{sr_predict}
\alias{sr_predict}
\title{sr predict}
\usage{
sr_predict(base, Q, eps = 0.5)
}
\arguments{
  \item{base}{An sr_base object returned by sr_prepare.}
  \item{Q}{Named row-stochastic transition matrix. All source labels in base must occur as rows; destination labels may differ. Extra source rows are ignored.}
  \item{eps}{Positive pseudocount.}
}
\description{Propagate observed and expected edge counts through the supplied transition matrix under independent per-cell label changes on a fixed graph. The score is the log ratio of expected counts, not the expected log score or a confidence interval.}
\value{List with O, E, score, and expected global_disagreement.}
\examples{
b <- sr_prepare(sr_simulate(500), 80)
sr_predict(b, sr_uniform(b$types, 0.1))$score
}
