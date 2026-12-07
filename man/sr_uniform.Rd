\name{sr_uniform}
\alias{sr_uniform}
\title{sr uniform}
\usage{
sr_uniform(types, p)
}
\arguments{
  \item{types}{Unique character vector of cell-type names.}
  \item{p}{Expected uniform label-change probability in [0,1].}
}
\description{Construct a named transition matrix with equal off-diagonal probabilities.}
\value{A row-stochastic square matrix.}
\examples{
sr_uniform(c("A", "B", "C"), 0.1)
}
