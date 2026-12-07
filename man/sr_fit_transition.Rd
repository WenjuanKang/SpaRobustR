\name{sr_fit_transition}
\alias{sr_fit_transition}
\title{sr fit transition}
\usage{
sr_fit_transition(reference, alternative)
}
\arguments{
  \item{reference}{Paired reference labels, without missing values.}
  \item{alternative}{Paired alternative labels, in the same order, without missing values.}
}
\description{Estimate conditional label-transition probabilities from paired labels, preferably in a separate calibration set. Labels need not be ground truth.}
\value{A named row-stochastic matrix with source rows and destination columns.}
\examples{
sr_fit_transition(c("A", "A", "B"), c("A", "B", "B"))
}
