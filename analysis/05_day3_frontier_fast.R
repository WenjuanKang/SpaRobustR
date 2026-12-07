# SpaRobustR Day 3: equivalent faster implementation, no change to estimator.
# Run from project root: Rscript 05_day3_frontier_fast.R
source("03_analytic_frontier.R")

frontier_fast <- function(base, types, max_error=.20, delta=.25,
                          min_expected=20, eps=.5) {
  stopifnot(max_error>0,max_error<=1,delta>0,min_expected>0,eps>0)
  k <- length(types)
  pp <- which(upper.tri(base$O),arr.ind=TRUE)
  s <- score(base$O,base$E,eps)[pp]
  e0 <- base$E[pp]
  eligible <- abs(s)>=delta & e0>=min_expected
  n <- nrow(pp)
  q <- 2^(sign(s)*delta)
  scenarios <- list(uniform=make_direction(base$n))
  for(i in seq_len(k)) for(j in setdiff(seq_len(k),i)) {
    scenarios[[sprintf("%s -> %s",types[i],types[j])]] <-
      make_direction(base$n,i,j)
  }
  out <- vector("list",length(scenarios))
  for (i in seq_along(scenarios)) {
    dd <- scenarios[[i]]
    H <- dd$H
    cap <- min(max_error,dd$cap)
    oc <- coef_mat(base$O,H)
    ec <- coef_mat(base$E,H)
    o <- do.call(cbind,lapply(oc,function(m) m[pp]))
    e <- do.call(cbind,lapply(ec,function(m) m[pp]))
    margin <- (o-q*e)*sign(s)
    margin[,1] <- margin[,1]+sign(s)*eps*(1-q)
    support <- e
    support[,1] <- support[,1]-min_expected
    te <- ts <- rep(NA_real_,n)
    for (j in which(eligible)) {
      te[j] <- first_negative(margin[j,],cap)
      ts[j] <- first_negative(support[j,],cap)
    }
    hit <- pmin(te,ts,na.rm=TRUE)
    oe <- o[,1]+cap*(o[,2]+cap*o[,3])
    ee <- e[,1]+cap*(e[,2]+cap*e[,3])
    out[[i]] <- data.frame(
      type_a=types[pp[,1]],type_b=types[pp[,2]],
      scenario=names(scenarios)[i],original_score=s,original_expected=e0,
      eligible=eligible,domain_max=cap,score_failure=te,
      support_failure=ts,first_failure=hit,
      status=ifelse(!eligible,"baseline_ineligible",
                    ifelse(is.na(hit),"right_censored","failure")),
      endpoint_score=score(oe,ee,eps),endpoint_expected=ee)
  }
  do.call(rbind,out)
}

compare_frontiers <- function(ref, new, tol=1e-8) {
  stopifnot(identical(names(ref),names(new)),nrow(ref)==nrow(new))
  res <- lapply(names(ref),function(nm) {
    a <- ref[[nm]]; b <- new[[nm]]
    if (is.numeric(a) && is.numeric(b)) {
      ok_na <- identical(is.na(a),is.na(b))
      keep <- is.finite(a)&is.finite(b)
      dif <- if(any(keep)) max(abs(a[keep]-b[keep])) else 0
      pass <- ok_na && all(is.finite(a)==is.finite(b)) &&
        all(abs(a[keep]-b[keep])<=tol*pmax(1,abs(a[keep])))
    } else {
      dif <- NA_real_
      pass <- identical(as.character(a),as.character(b))
    }
    data.frame(field=nm,pass=pass,max_abs_difference=dif)
  })
  do.call(rbind,res)
}

# Verify on the original simulation and the original ROI, without overwriting Day 2.
dir.create("day3_results",showWarnings=FALSE)
d <- simulate_cells()
types <- sort(unique(d$cell_type))
base <- counts(match(d$cell_type,types),build_edges(d,35),length(types))
a <- frontier(base,types)
b <- frontier_fast(base,types)
qc1 <- compare_frontiers(a,b)
write.csv(qc1,"day3_results/simulation_equivalence.csv",row.names=FALSE)
stopifnot(all(qc1$pass))

d <- read.csv("day2_data/xenium_r1_ROI.csv",stringsAsFactors=FALSE)
types <- sort(unique(d$cell_type))
gtime <- system.time({
  base <- counts(match(d$cell_type,types),build_edges(d,35),length(types))
})
old <- read.csv("day2_results/analytic_frontiers.csv",stringsAsFactors=FALSE)
# Both algorithms use the same precomputed base, on the same R session.
oldtime <- system.time(ref <- frontier(base,types))
newtime <- system.time(new <- frontier_fast(base,types))
qc2 <- compare_frontiers(ref,new)
qc3 <- compare_frontiers(old,new)
write.csv(qc2,"day3_results/ROI_equivalence_same_session.csv",row.names=FALSE)
write.csv(qc3,"day3_results/ROI_equivalence_day2.csv",row.names=FALSE)
print(qc2)
print(qc3)
timing <- data.frame(graph_seconds=gtime[["elapsed"]],
                     original_seconds=oldtime[["elapsed"]],
                     fast_seconds=newtime[["elapsed"]],
                     same_session_speedup=oldtime[["elapsed"]]/newtime[["elapsed"]])
write.csv(timing,"day3_results/timing.csv",row.names=FALSE)
print(timing)
stopifnot(all(qc2$pass),all(qc3$pass))
write.csv(new,"day3_results/analytic_frontiers_fast.csv",row.names=FALSE)
cat("PASS: simulation and ROI equivalence checks\n")
