\name{sr_prepare}
\alias{sr_prepare}
\title{sr prepare}
\usage{
sr_prepare(data, radius = 35)
}
\arguments{
  \item{data}{Data frame with numeric x, y and cell_type; optional unique cell_id and single sample_id.}
  \item{radius}{Positive radius in the same physical units as x and y.}
}
\description{Build a fixed radius graph for a single tissue section and aggregate directed edge counts.}
\value{An sr_base list of observed O and random-label expected E matrices, label counts n, types, radius, n_cells and n_edges (directed).}
\examples{
b <- sr_prepare(sr_simulate(500), 80)
b$n
}
