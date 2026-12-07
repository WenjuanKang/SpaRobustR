# SpaRobustR Day 7: final sensitivity audit of STHELAR held-out validation.
# Run from project root; existing Day 1--6 outputs are untouched.
# Rscript 09_day7_validation_audit.R [coords.csv.gz] [meta.parquet or csv]
source("03_analytic_frontier.R")
stopifnot(requireNamespace("dbscan", quietly=TRUE))
args <- commandArgs(TRUE)
cp <- if(length(args)>=1) args[1] else "day6_data/lung_s1_STHELAR_cells.csv.gz"
mp <- if(length(args)>=2) args[2] else "day6_data/lung_s1_cell_metadata.parquet"
out <- "day7_results"
dir.create(out,showWarnings=FALSE)
write_out <- function(x,nm) write.csv(x,file.path(out,nm),row.names=FALSE)
coords <- read.csv(cp,colClasses=c(cell_id="character"),stringsAsFactors=FALSE)
meta <- if(grepl("\\.parquet$",mp,ignore.case=TRUE)) {
  stopifnot(requireNamespace("arrow",quietly=TRUE))
  as.data.frame(arrow::read_parquet(mp))
} else read.csv(mp,colClasses=c(cell_id="character"),stringsAsFactors=FALSE)
stopifnot(all(c("cell_id","x_centroid","y_centroid") %in% names(coords)),
          all(c("cell_id","cells_final_label_group","cells_singleR_group") %in% names(meta)))
ci <- trimws(as.character(coords$cell_id)); mi <- trimws(as.character(meta$cell_id))
stopifnot(!anyNA(ci),!anyNA(mi),all(nzchar(ci)),all(nzchar(mi)),
          !anyDuplicated(ci),!anyDuplicated(mi))
idx <- match(mi,ci)
stopifnot(!anyNA(idx),length(ci)==length(mi))
collapse <- function(x) {
  x <- trimws(as.character(x)); x[x %in% c("Unknown","Less10","Stem_like")] <- "Other"; x
}
ref <- collapse(meta$cells_final_label_group); alt <- collapse(meta$cells_singleR_group)
if("sthelar_final_label" %in% names(coords)){
  ref2 <- collapse(coords$sthelar_final_label[idx])
  stopifnot(!anyNA(ref2),!anyNA(ref),all(ref2==ref))
}
keep <- !is.na(ref)&!is.na(alt)&nzchar(ref)&nzchar(alt)&
  is.finite(coords$x_centroid[idx])&is.finite(coords$y_centroid[idx])
stopifnot(mean(keep)>=.80)
d <- data.frame(x=coords$x_centroid[idx[keep]],y=coords$y_centroid[idx[keep]],
                ref=ref[keep],alt=alt[keep],stringsAsFactors=FALSE)
types <- sort(unique(c(d$ref,d$alt))); k <- length(types)
z0 <- match(d$ref,types); z1 <- match(d$alt,types)
# Support-aware baselines estimated entirely in the calibration region.
# Source-only classes must change labels, as no corresponding alternative label exists.
# Uniform_support: equal destinations among observed alternative labels (excluding source).
# Rate_matched: same per-source flip probabilities as Q, but destination probabilities
# are proportional to overall calibration alternative-label frequencies, excluding source.
baseline_Q <- function(Q,C,w) {
  stopifnot(all(is.finite(w)),abs(sum(w)-1)<1e-8)
  dest <- which(colSums(C)>0)
  stopifnot(length(dest)>=2)
  can_stay <- seq_len(nrow(Q)) %in% dest
  forced <- sum(w[!can_stay])
  p <- sum(w*(1-diag(Q)))
  r <- if(sum(w[can_stay])>0) (p-forced)/sum(w[can_stay]) else 0
  stopifnot(r>=-1e-8,r<=1+1e-8)
  r <- max(0,min(1,r))
  U <- V <- matrix(0,nrow(Q),ncol(Q))
  marg <- colSums(C)
  for(i in seq_len(nrow(Q))){
    j <- setdiff(dest,i)
    flip <- if(can_stay[i]) r else 1
    U[i,j] <- flip/length(j); if(can_stay[i]) U[i,i] <- 1-flip
    flip2 <- if(can_stay[i]) 1-Q[i,i] else 1
    V[i,j] <- flip2*marg[j]/sum(marg[j])
    if(can_stay[i]) V[i,i] <- 1-flip2
  }
  stopifnot(max(abs(rowSums(U)-1))<1e-8,max(abs(rowSums(V)-1))<1e-8,
            abs(sum(w*(1-diag(U)))-p)<1e-8,
            abs(sum(w*(1-diag(V)))-p)<1e-8)
  list(U=U,V=V,p=p)
}
# Small deterministic test: destination 3 is absent, source 3 cannot stay.
Ctest <- matrix(c(8,2,0, 3,7,0, 6,4,0),3,byrow=TRUE)
Qtest <- Ctest/rowSums(Ctest)
bt <- baseline_Q(Qtest,Ctest,c(.3,.4,.3))
stopifnot(all(bt$U[,3]==0),all(bt$V[,3]==0),abs(bt$U[3,3])<1e-12)
tile_size <- 1000; min_tile <- 500; min_train <- 30; min_n <- 30; min_e <- 20; eps <- .5
bx <- floor(d$x/tile_size); by <- floor(d$y/tile_size)
blocks <- split(seq_len(nrow(d)),paste(bx,by,sep="_"))
res <- list(); qc <- list(); h <- j <- 0L
for(radius in c(20,35,50)){
  for(nm in names(blocks)){
    te <- blocks[[nm]]; ix <- bx[te[1]]; iy <- by[te[1]]
    tr <- which(!(d$x>=ix*tile_size-radius & d$x<(ix+1)*tile_size+radius &
                  d$y>=iy*tile_size-radius & d$y<(iy+1)*tile_size+radius))
    nt <- tabulate(z0[te],nbins=k); nr <- tabulate(z0[tr],nbins=k)
    status <- if(length(te)<min_tile) "small_tile" else if(any(nt>0&nr<min_train)) "insufficient_calibration" else "tested"
    j <- j+1L
    qc[[j]] <- data.frame(radius=radius,tile=nm,n_test=length(te),n_train=length(tr),status=status,n_pairs=0L)
    if(status!="tested") next
    C <- matrix(tabulate(z0[tr]+(z1[tr]-1L)*k,nbins=k*k),k,k)
    Q <- diag(k); nz <- nr>0; Q[nz,] <- C[nz,,drop=FALSE]/nr[nz]
    bb <- baseline_Q(Q,C,nt/sum(nt))
    U0 <- make_Q(k,bb$p)
    ed <- tryCatch(build_edges(d[te,c("x","y")],radius),error=function(e) NULL)
    if(is.null(ed)){qc[[j]]$status <- "graph_failed"; next}
    base <- counts(z0[te],ed,k); actual <- counts(z1[te],ed,k)
    pred <- expected_counts(base,Q); uni <- expected_counts(base,U0)
    us <- expected_counts(base,bb$U); vm <- expected_counts(base,bb$V)
    S0 <- score(base$O,base$E,eps); S1 <- score(actual$O,actual$E,eps)
    ST <- score(pred$O,pred$E,eps); SU <- score(uni$O,uni$E,eps)
    SS <- score(us$O,us$E,eps); SV <- score(vm$O,vm$E,eps)
    pp <- which(upper.tri(S0),arr.ind=TRUE)
    # Primary comparison: labels present in BOTH calibration annotation sets.
    # All paired cells, including Other and Specialized, remain in the graph.
    common <- which(rowSums(C)>0 & colSums(C)>0)
    aa <- pp[,1]; b <- pp[,2]
    eligible <- aa %in% common & b %in% common &
      abs(S0[pp])>=.25 & base$E[pp]>=min_e & nt[aa]>=min_n & nt[b]>=min_n
    pp <- pp[eligible,,drop=FALSE]; qc[[j]]$n_pairs <- nrow(pp)
    if(!nrow(pp)) next
    h <- h+1L
    r <- data.frame(radius=radius,tile=nm,type_a=types[pp[,1]],type_b=types[pp[,2]],
      n_ref_a=nt[pp[,1]],n_ref_b=nt[pp[,2]],score_reference=S0[pp],
      score_observed_alt=S1[pp],score_targeted=ST[pp],score_uniform=SU[pp],
      score_uniform_support=SS[pp],score_rate_matched=SV[pp],
      expected_reference=base$E[pp],expected_observed_alt=actual$E[pp],
      expected_targeted=pred$E[pp],expected_uniform=uni$E[pp],
      expected_uniform_support=us$E[pp],expected_rate_matched=vm$E[pp],
      predicted_disagreement=bb$p,observed_disagreement=mean(z0[te]!=z1[te]))
    res[[h]] <- r
  }
  cat("Finished radius",radius,"\n"); flush.console()
}
stopifnot(length(res)>0)
r <- do.call(rbind,res)
write_out(r,"shared_label_associations.csv")
write_out(do.call(rbind,qc),"fold_QC.csv")
methods <- c("targeted","uniform","uniform_support","rate_matched","reference")
summ <- function(x,delta){
  x <- x[abs(x$score_reference)>=delta,,drop=FALSE]
  if(!nrow(x)) return(NULL)
  obs <- sign(x$score_reference)*x$score_observed_alt>=delta & x$expected_observed_alt>=min_e
  do.call(rbind,lapply(methods,function(m){
    ss <- x[[paste0("score_",m)]]; ee <- x[[paste0("expected_",m)]]
    pr <- sign(x$score_reference)*ss>=delta & ee>=min_e
    tp <- sum(pr&obs); tn <- sum(!pr&!obs); fp <- sum(pr&!obs); fn <- sum(!pr&obs)
    data.frame(delta=delta,method=m,n_pairs=nrow(x),n_tiles=length(unique(x$tile)),
      MAE=mean(abs(ss-x$score_observed_alt)),RMSE=sqrt(mean((ss-x$score_observed_alt)^2)),
      accuracy=mean(pr==obs),balanced_accuracy=if(any(obs)&&any(!obs)) (tp/sum(obs)+tn/sum(!obs))/2 else NA_real_,
      TP=tp,TN=tn,FP=fp,FN=fn,observed_support_failure=sum(x$expected_observed_alt<min_e))
  }))
}
pooled <- list(); bytile <- list()
for(rad in sort(unique(r$radius))){
  rr <- r[r$radius==rad,,drop=FALSE]
  for(delta in c(.25,.5)){
    p <- summ(rr,delta)
    if(!is.null(p)) pooled[[length(pooled)+1L]] <- cbind(radius=rad,p)
    for(nm in unique(rr$tile)){
      s <- summ(rr[rr$tile==nm,,drop=FALSE],delta)
      if(!is.null(s)) bytile[[length(bytile)+1L]] <- cbind(radius=rad,tile=nm,s)
    }
  }
}
pooled <- do.call(rbind,pooled); bytile <- do.call(rbind,bytile)
write_out(pooled,"summary_pooled.csv")
write_out(bytile,"summary_by_tile.csv")
# Compare the new primary subset to Day 6 records when those files exist.
old_path <- "day6_results/heldout_associations.csv"
if(file.exists(old_path)){
 old <- read.csv(old_path,stringsAsFactors=FALSE)
 rr <- r[r$radius==35,,drop=FALSE]
 joined <- merge(rr,old,by=c("tile","type_a","type_b"),suffixes=c(".new",".old"))
 stopifnot(nrow(joined)==nrow(rr))
 vals <- c("score_reference","score_observed_alt","score_targeted","score_uniform",
           "expected_reference","expected_observed_alt","expected_targeted","expected_uniform")
 err <- vapply(vals,function(v)max(abs(joined[[paste0(v,".new")]]-joined[[paste0(v,".old")]])),numeric(1))
 write_out(data.frame(field=names(err),max_abs_difference=as.numeric(err)),"day6_equivalence.csv")
 stopifnot(all(err<1e-6))
}
writeLines(c("Shared-label evaluation defined only by calibration label support, not held-out outcomes.",
 "All paired cells retained in graphs. No true label or independent patient claims.",
 "Uniform_support: calibration destination support, matched expected global disagreement.",
 "Rate_matched: calibration destination prevalence and per-source disagreement matched.",
 "Radii 20, 35, 50 um; thresholds 0.25, 0.5; 1000 um tiles and radius-matched buffer.",
 "Same slide cross-validation; overlapping training regions; no independent record P values.",
 capture.output(sessionInfo())),file.path(out,"day7_log.txt"))
print(pooled)
cat("PASS: Day 7 audit completed\n")
