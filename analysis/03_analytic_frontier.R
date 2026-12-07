# SpaRobustR v0.0.2: scenario-specific analytical mean-count effect frontier.
# Rscript 03_analytic_frontier.R [cells.csv] [radius] [output_dir]
# Requires dbscan only. Does not estimate true misclassification rates.
source('01_pilot.R')

# Q(t) = I + t H, t is the expected GLOBAL relabeling fraction.
# Scale each direction by original cell abundance; cap when any row reaches 100%.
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
frontier <- function(base, types, max_error=.20, delta=.25, min_expected=20, eps=.5) {
  stopifnot(max_error>0,max_error<=1,delta>0,min_expected>0,eps>0)
  k <- length(types); s0 <- score(base$O,base$E,eps)
  pp <- which(upper.tri(base$O),arr.ind=TRUE)
  scenarios <- list(uniform=make_direction(base$n))
  for(i in seq_len(k)) for(j in setdiff(seq_len(k),i)) {
    scenarios[[sprintf('%s -> %s',types[i],types[j])]] <- make_direction(base$n,i,j)
  }
  out <- list(); ii <- 0L
  for(nm in names(scenarios)) {
    d <- scenarios[[nm]]; H <- d$H; cap <- min(max_error,d$cap)
    stopifnot(max(abs(rowSums(H)))<1e-8, abs(sum(base$n/sum(base$n)*(-diag(H)))-1)<1e-8)
    oc <- coef_mat(base$O,H); ec <- coef_mat(base$E,H)
    for(l in seq_len(nrow(pp))) {
      a <- pp[l,1]; b <- pp[l,2]; s <- s0[a,b]; eligible <- abs(s)>=delta && base$E[a,b]>=min_expected
      o <- vapply(oc,function(m)m[a,b],numeric(1)); e <- vapply(ec,function(m)m[a,b],numeric(1))
      # Directional score threshold: positive O+eps >= 2^delta(E+eps);
      # negative O+eps <= 2^-delta(E+eps). Expected edge support separate.
      q <- 2^(sign(s)*delta); margin <- sign(s)*(o-q*e+c(eps*(1-q),0,0))
      support <- e-c(min_expected,0,0)
      te <- if(eligible) first_negative(margin,cap) else NA_real_
      ts <- if(eligible) first_negative(support,cap) else NA_real_
      hit <- c(te,ts); t0 <- if(any(!is.na(hit))) min(hit,na.rm=TRUE) else NA_real_
      ii <- ii+1L
      out[[ii]] <- data.frame(type_a=types[a],type_b=types[b],scenario=nm,original_score=s,
        original_expected=base$E[a,b],eligible=eligible,domain_max=cap,
        score_failure=te,support_failure=ts,first_failure=t0,
        status=if(!eligible)'baseline_ineligible' else if(is.na(t0))'right_censored' else 'failure',
        endpoint_score=score(polyval(o,cap),polyval(e,cap),eps),endpoint_expected=polyval(e,cap))
    }
  }
  do.call(rbind,out)
}
if(sys.nframe()==0L) {
  if(!requireNamespace('dbscan',quietly=TRUE)) stop('Install dbscan first')
  a <- commandArgs(TRUE); d <- if(length(a)) read.csv(a[1],stringsAsFactors=FALSE) else simulate_cells()
  radius <- if(length(a)>=2) as.numeric(a[2]) else 35
  output <- if(length(a)>=3) a[3] else 'day1_v002_results'
  stopifnot(all(c('x','y','cell_type') %in% names(d)))
  if('sample_id' %in% names(d)) stopifnot(!anyNA(d$sample_id),length(unique(d$sample_id))==1)
  if('cell_id' %in% names(d)) stopifnot(!anyNA(d$cell_id),!anyDuplicated(d$cell_id))
  d$cell_type <- trimws(as.character(d$cell_type)); stopifnot(!anyNA(d$cell_type),all(nzchar(d$cell_type)))
  types <- sort(unique(d$cell_type)); stopifnot(length(types)>=2)
  gtime <- system.time({edges <- build_edges(d,radius); base <- counts(match(d$cell_type,types),edges,length(types))})
  atime <- system.time(res <- frontier(base,types))
  dir.create(output,recursive=TRUE,showWarnings=FALSE)
  write.csv(res,file.path(output,'analytic_frontiers.csv'),row.names=FALSE)
  writeLines(c(sprintf('Cells: %d; directed edges: %d',nrow(d),length(edges$i)),
    sprintf('Graph/count seconds: %.3f; frontier seconds: %.3f',gtime[['elapsed']],atime[['elapsed']]),
    'Scenario-specific mean-count frontier, not a probability, confidence interval, or universal worst case.',capture.output(sessionInfo())),file.path(output,'analytic_log.txt'))
  print(head(res,12))
}
