\name{sr_simulate}
\alias{sr_simulate}
\title{sr simulate}
\usage{
sr_simulate(n = 5000L, seed = 42L)
}
\arguments{
  \item{n}{Number of cells.}
  \item{seed}{Integer random seed; sets the R random-number state.}
}
\description{Generate a synthetic tissue with three labels.}
\value{A data frame containing cell_id, x, y and cell_type.}
\examples{
d <- sr_simulate(500, 42)
}
