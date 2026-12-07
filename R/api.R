# Public API. No file I/O or scripts executed on package load.
# All thresholds refer to mean-count scores, not inferential significance.
scalar_num <- function(x, name, lower, upper=Inf, strict=FALSE) {
  if(!is.numeric(x) || length(x)!=1L || !is.finite(x) ||
     x>upper || (if(strict) x<=lower else x<lower)) stop("Invalid ", name, call.=FALSE)
  invisible(x)
}
valid_names <- function(x) is.character(x) && length(x)>0L &&
  !anyNA(x) && all(nzchar(x)) && !anyDuplicated(x)
check_base <- function(base) {
  if(!inherits(base,"sr_base")) stop("Use sr_prepare() first",call.=FALSE)
  invisible(base)
}
sr_simulate <- function(n=5000L, seed=42L) {
  scalar_num(n,"n",2); scalar_num(seed,"seed",0,.Machine$integer.max)
  stopifnot(n==as.integer(n),seed==as.integer(seed))
  simulate_cells(as.integer(n),as.integer(seed))
}
sr_prepare <- function(data, radius=35) {
  scalar_num(radius,"radius",0,strict=TRUE)
  if(!is.data.frame(data) || !all(c("x","y","cell_type") %in% names(data)))
    stop("data must have x, y, and cell_type columns",call.=FALSE)
  if(nrow(data)<2L) stop("At least two cells required",call.=FALSE)
  if("sample_id" %in% names(data) && (anyNA(data$sample_id) ||
     any(!nzchar(trimws(as.character(data$sample_id)))) || length(unique(data$sample_id))!=1L))
    stop("Use one tissue section at a time",call.=FALSE)
  if("cell_id" %in% names(data) && (anyNA(data$cell_id) ||
     any(!nzchar(trimws(as.character(data$cell_id)))) || anyDuplicated(trimws(as.character(data$cell_id)))))
    stop("Cell IDs must be unique and non-missing",call.=FALSE)
  z <- trimws(as.character(data$cell_type))
  if(anyNA(z) || any(!nzchar(z))) stop("Missing cell labels",call.=FALSE)
  types <- sort(unique(z)); if(length(types)<2L) stop("At least two cell types required",call.=FALSE)
  ed <- build_edges(as.data.frame(data),radius)
  b <- counts(match(z,types),ed,length(types))
  dimnames(b$O) <- dimnames(b$E) <- list(types,types)
  names(b$n) <- types
  b$types <- types; b$radius <- radius; b$n_cells <- nrow(data); b$n_edges <- length(ed$i)
  structure(b,class="sr_base")
}
sr_uniform <- function(types, p) {
  stopifnot(valid_names(types),length(types)>=2L)
  scalar_num(p,"p",0,1)
  q <- make_Q(length(types),p); dimnames(q) <- list(types,types); q
}
sr_fit_transition <- function(reference, alternative) {
  a <- trimws(as.character(reference)); b <- trimws(as.character(alternative))
  if(length(a)!=length(b) || !length(a) || anyNA(a) || anyNA(b) || any(!nzchar(a)) || any(!nzchar(b)))
    stop("Provide equal-length, paired, non-missing labels",call.=FALSE)
  ctab <- table(a,b)
  q <- unclass(prop.table(ctab,1)); names(dimnames(q)) <- NULL
  q
}
sr_predict <- function(base, Q, eps=0.5) {
  check_base(base); scalar_num(eps,"eps",0,strict=TRUE)
  if(!is.matrix(Q) || !is.numeric(Q) || !valid_names(rownames(Q)) || !valid_names(colnames(Q)) ||
     !all(base$types %in% rownames(Q)) || any(!is.finite(Q)) || any(Q<0) ||
     any(abs(rowSums(Q)-1)>1e-8)) stop("Q must be a named row-stochastic matrix with all source types",call.=FALSE)
  Q <- Q[base$types,,drop=FALSE]
  a <- expected_counts(base,Q)
  list(O=a$O,E=a$E,score=score(a$O,a$E,eps),
       global_disagreement=sum(base$n/base$n_cells*vapply(seq_along(base$types),function(i){
         j <- match(base$types[i],colnames(Q)); if(is.na(j)) 1 else 1-Q[i,j]
       },numeric(1))))
}
sr_frontier <- function(base,max_error=.20,delta=.25,min_expected=20,eps=.5,
                        directions=NULL,include_uniform=TRUE,retained_fraction=0,min_cells=0) {
  check_base(base)
  scalar_num(max_error,"max_error",0,1,TRUE); scalar_num(delta,"delta",0,strict=TRUE)
  scalar_num(min_expected,"min_expected",0,strict=TRUE); scalar_num(eps,"eps",0,strict=TRUE)
  scalar_num(retained_fraction,"retained_fraction",0,1); scalar_num(min_cells,"min_cells",0)
  stopifnot(is.logical(include_uniform),length(include_uniform)==1L,!is.na(include_uniform))
  types <- base$types; k <- length(types)
  if(is.null(directions)) {
    directions <- expand.grid(to=types,from=types,stringsAsFactors=FALSE)
    directions <- directions[directions$from!=directions$to,c("from","to"),drop=FALSE]
  }
  if(!is.data.frame(directions) || !all(c("from","to") %in% names(directions)))
    stop("directions must be a data.frame with from and to",call.=FALSE)
  from <- match(as.character(directions$from),types); to <- match(as.character(directions$to),types)
  if(anyNA(from)||anyNA(to)||any(from==to)||anyDuplicated(data.frame(from,to)))
    stop("Directions must be unique, distinct, known cell types",call.=FALSE)
  scenarios <- if(include_uniform) list(uniform=make_direction(base$n)) else list()
  for(i in seq_along(from)) scenarios[[sprintf("%s -> %s",types[from[i]],types[to[i]])]] <- make_direction(base$n,from[i],to[i])
  if(!length(scenarios)) stop("No scenarios requested",call.=FALSE)
  # Same Day 3 vectorized polynomial implementation, with Day 5 relative cutoff.
  pp <- which(upper.tri(base$O),arr.ind=TRUE)
  s <- score(base$O,base$E,eps)[pp]; e0 <- base$E[pp]
  eligible <- abs(s)>=delta & e0>=min_expected & base$n[pp[,1]]>=min_cells & base$n[pp[,2]]>=min_cells
  n <- nrow(pp); q <- 2^(sign(s)*pmax(delta,retained_fraction*abs(s)))
  out <- vector("list",length(scenarios))
  for(i in seq_along(scenarios)) {
    dd <- scenarios[[i]]; H <- dd$H; cap <- min(max_error,dd$cap)
    oc <- coef_mat(base$O,H); ec <- coef_mat(base$E,H)
    o <- do.call(cbind,lapply(oc,function(m)m[pp])); e <- do.call(cbind,lapply(ec,function(m)m[pp]))
    margin <- (o-q*e)*sign(s); margin[,1] <- margin[,1]+sign(s)*eps*(1-q)
    support <- e; support[,1] <- support[,1]-min_expected
    te <- ts <- rep(NA_real_,n)
    for(j in which(eligible)) {te[j] <- first_negative(margin[j,],cap); ts[j] <- first_negative(support[j,],cap)}
    hit <- pmin(te,ts,na.rm=TRUE)
    oe <- o[,1]+cap*(o[,2]+cap*o[,3]); ee <- e[,1]+cap*(e[,2]+cap*e[,3])
    out[[i]] <- data.frame(type_a=types[pp[,1]],type_b=types[pp[,2]],scenario=names(scenarios)[i],
      original_score=s,original_expected=e0,eligible=eligible,domain_max=cap,score_failure=te,
      support_failure=ts,first_failure=hit,status=ifelse(!eligible,"baseline_ineligible",ifelse(is.na(hit),"right_censored","failure")),
      endpoint_score=score(oe,ee,eps))
    out[[i]]$endpoint_expected <- ee
    # Convert expected global fraction to the within-source fraction (uniform: same).
    scale <- max(-diag(H)); out[[i]]$source_rate_cap <- cap*scale
    out[[i]]$score_failure_source <- te*scale; out[[i]]$support_failure_source <- ts*scale
    out[[i]]$effect_cutoff <- pmax(delta,retained_fraction*abs(s))
  }
  ans <- do.call(rbind,out); rownames(ans) <- NULL; ans
}
