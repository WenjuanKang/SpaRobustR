# Run in the directory containing 01_pilot.R: Rscript 00_test_math.R
# Base R only; exhaustive check for a graph whose edges share cells.
source('01_pilot.R')
z <- c(1L,1L,2L,3L); k <- 3L
edges <- list(i=c(1L,2L,2L,3L,2L,4L),j=c(2L,1L,3L,2L,4L,2L),n=4L)
base <- counts(z,edges,k)
Q <- make_Q(k,.17)
ana <- expected_counts(base,Q)
g <- as.matrix(expand.grid(rep(list(seq_len(k)),length(z))))
O <- E <- matrix(0,k,k)
for (r in seq_len(nrow(g))) {
  zz <- g[r,]; w <- prod(Q[cbind(z,zz)]); cc <- counts(zz,edges,k)
  O <- O + w*cc$O; E <- E + w*cc$E
}
stopifnot(max(abs(O-ana$O))<1e-10, max(abs(E-ana$E))<1e-10)
stopifnot(isTRUE(all.equal(base$O,expected_counts(base,diag(k))$O)),
          isTRUE(all.equal(base$E,expected_counts(base,diag(k))$E)))
cat('PASS: exact first moments and zero-noise identity\n')
