simulate_cells <- function(n = 5000L, seed = 42L) {
  set.seed(seed)
  x <- runif(n, 0, 1000); y <- runif(n, 0, 1000)
  w <- cbind(A = ifelse(x < 500, 0.72, 0.08),
             B = ifelse(x < 500, 0.24, 0.12),
             C = ifelse(x < 500, 0.04, 0.80))
  u <- runif(n)
  z <- 1L + as.integer(u > w[, 1]) + as.integer(u > w[, 1] + w[, 2])
  data.frame(cell_id = seq_len(n), x = x, y = y, cell_type = colnames(w)[z])
}

build_edges <- function(d, radius) {
  stopifnot(nrow(d) > 1L, is.finite(radius), radius > 0)
  xy <- as.matrix(d[, c("x", "y")])
  if (!is.numeric(xy) || any(!is.finite(xy))) stop("Coordinates must be finite numeric values")
  if (anyDuplicated(as.data.frame(xy))) warning("Duplicate coordinates: check segmentation / IDs")
  nb <- dbscan::frNN(xy, eps = radius, sort = FALSE)$id
  i <- rep(seq_len(nrow(xy)), lengths(nb))
  j <- unlist(nb, use.names = FALSE)
  keep <- i < j
  i <- i[keep]; j <- j[keep]
  if (!length(i)) stop("No edges; check radius and coordinate units")
  # Directed representation of an undirected graph; every edge counted twice.
  list(i = c(i, j), j = c(j, i), n = nrow(xy))
}

counts <- function(z, e, k) {
  O <- matrix(tabulate(z[e$i] + (z[e$j] - 1L) * k, nbins = k*k), k, k)
  nk <- tabulate(z, nbins = k)
  E <- length(e$i) / (as.double(e$n) * (e$n - 1)) *
    (tcrossprod(as.numeric(nk)) - diag(as.numeric(nk), nrow = k))
  list(O = O, E = E, n = nk)
}

make_Q <- function(k, p, target = NULL) {
  # Q[a,b] = P(new label b | original label a), a sensitivity assumption.
  # p is a per-cell flip probability for uniform, and per-target-cell for targeted.
  stopifnot(k >= 2, p >= 0, p <= 1)
  if (is.null(target)) {
    Q <- matrix(p/(k-1), k, k); diag(Q) <- 1-p
  } else {
    stopifnot(length(target) == 2, length(unique(target)) == 2, all(target %in% seq_len(k)))
    Q <- diag(k); a <- target[1]; b <- target[2]
    Q[a,a] <- Q[b,b] <- 1-p; Q[a,b] <- Q[b,a] <- p
  }
  Q
}

expected_counts <- function(base, Q) {
  # Exact first moments under independent relabeling of cells.
  # Not the expected log ratio. O/E are transformed separately.
  list(O = crossprod(Q, base$O %*% Q), E = crossprod(Q, base$E %*% Q))
}

relabel <- function(z, Q) {
  out <- z
  for (a in seq_len(nrow(Q))) {
    ix <- which(z == a)
    if (length(ix)) out[ix] <- sample.int(ncol(Q), length(ix), replace = TRUE, prob = Q[a,])
  }
  out
}

score <- function(O, E, eps = 0.5) log2((O + eps)/(E + eps))


make_direction <- function(n, from=NULL, to=NULL) {
  k <- length(n); stopifnot(k>=2, all(n>0))
  if (is.null(from)) {
    H <- matrix(1/(k-1),k,k); diag(H) <- -1
  } else {
    stopifnot(length(from)==1, length(to)==1, from!=to, from %in% seq_len(k), to %in% seq_len(k))
    H <- matrix(0,k,k); H[from,to] <- 1; H[from,from] <- -1
  }
  H <- H / sum(n/sum(n)*(-diag(H)))
  list(H=H, cap=min(1, 1/max(-diag(H))))
}
coef_mat <- function(M,H) list(M, crossprod(H,M)+M%*%H, crossprod(H,M%*%H))
polyval <- function(co,t) co[1]+t*(co[2]+t*co[3])
# First boundary of an open negative region of a quadratic; NA = no failure in domain.
# Equality is retained; the boundary is the infimum of the strict failure set.
first_negative <- function(co, cap, tol=1e-10) {
  sc <- max(abs(co)); if(sc==0) return(NA_real_)
  co <- co/sc
  if(co[1] < -tol) return(0)
  if(cap<=0) return(NA_real_)
  # Rescale t to u=t/cap for numerical stability.
  cc <- co*c(1,cap,cap^2)
  roots <- if(abs(cc[3])>tol) polyroot(cc) else if(abs(cc[2])>tol) -cc[1]/cc[2] else numeric()
  rr <- Re(roots[abs(Im(roots))<1e-8]); rr <- rr[rr>0 & rr<1]
  b <- sort(unique(c(0,rr,1)))
  mid <- (head(b,-1)+tail(b,-1))/2
  fail <- which(vapply(mid,function(u) polyval(cc,u) < -tol, logical(1)))
  if(length(fail)) return(b[fail[1]]*cap)
  if(polyval(cc,1) < -tol) return(cap)
  NA_real_
}
