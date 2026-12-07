# SpaRobustR Day 6: external paired-annotation transfer benchmark.
# Run from existing project root. Inputs from the SAME STHELAR lung_s1 slide.
# Usage: Rscript 08_day6_external_validation.R [coordinates.csv.gz] [metadata.parquet or csv]
# Coordinates must be original Xenium centroid coordinates in micrometres.
# No data downloads; no modification of existing results.
source('03_analytic_frontier.R')
stopifnot(requireNamespace('dbscan',quietly=TRUE))
args <- commandArgs(TRUE)
coord_path <- if(length(args)>=1) args[1] else 'day6_data/lung_s1_cells.csv.gz'
meta_path <- if(length(args)>=2) args[2] else 'day6_data/lung_s1_cell_metadata.parquet'
out <- 'day6_results'; dir.create(out,showWarnings=FALSE)
stopifnot(file.exists(coord_path),file.exists(meta_path))
write_out <- function(d,name) write.csv(d,file.path(out,name),row.names=FALSE)
coords <- read.csv(coord_path,colClasses=c(cell_id='character'),stringsAsFactors=FALSE)
if(grepl('\\.parquet$',meta_path,ignore.case=TRUE)) {
 if(!requireNamespace('arrow',quietly=TRUE)) stop('Need arrow to read parquet; alternatively convert metadata to CSV on local computer and provide CSV path as argument 2.')
 meta <- as.data.frame(arrow::read_parquet(meta_path))
} else meta <- read.csv(meta_path,colClasses=c(cell_id='character'),stringsAsFactors=FALSE)
stopifnot(all(c('cell_id','x_centroid','y_centroid') %in% names(coords)),all(c('cell_id','cells_final_label_group','cells_singleR_group') %in% names(meta)))
coords$cell_id <- trimws(as.character(coords$cell_id)); meta$cell_id <- trimws(as.character(meta$cell_id))
stopifnot(!anyNA(coords$cell_id),!anyNA(meta$cell_id),all(nzchar(coords$cell_id)),all(nzchar(meta$cell_id)),!anyDuplicated(coords$cell_id),!anyDuplicated(meta$cell_id))
# Exact string join. No +/-1, no index conversion, no imputation.
idx <- match(meta$cell_id,coords$cell_id); matched <- !is.na(idx)
ref <- trimws(as.character(meta$cells_final_label_group)); alt <- trimws(as.character(meta$cells_singleR_group))
# Match the documented grouped categories. Retain Other as a category.
collapse <- function(x) { x[x %in% c('Unknown','Less10','Stem_like')] <- 'Other'; x }
ref <- collapse(ref); alt <- collapse(alt)
valid <- matched & !is.na(ref) & !is.na(alt) & nzchar(ref) & nzchar(alt) & is.finite(coords$x_centroid[idx]) & is.finite(coords$y_centroid[idx])
qc <- data.frame(n_coordinates=nrow(coords),n_metadata=nrow(meta),matched=sum(matched),metadata_match_fraction=mean(matched),coordinate_match_fraction=sum(matched)/nrow(coords),paired_valid=sum(valid),paired_fraction=mean(valid))
write_out(qc,'matching_QC.csv'); print(qc)
if(mean(matched)<.95) stop('Metadata ID match below 95%; verify source slide. No shifting allowed.')
if(mean(valid)<.80) stop('Paired label/coordinate coverage below 80%; inspect missingness first.')
d <- data.frame(cell_id=meta$cell_id[valid],x=coords$x_centroid[idx[valid]],y=coords$y_centroid[idx[valid]],ref=ref[valid],alt=alt[valid],stringsAsFactors=FALSE)
allowed <- c('Epithelial','Blood_vessel','Fibroblast_Myofibroblast','Myeloid','B_Plasma','T_NK','Melanocyte','Specialized','Other','Glioblastoma')
all_labels <- sort(unique(c(d$ref,d$alt)))
if(any(!all_labels %in% allowed)) {print(all_labels); stop('Unexpected label categories; inspect mapping rather than guessing.')}
types <- all_labels; k <- length(types); stopifnot(k>=2)
z0 <- match(d$ref,types); z1 <- match(d$alt,types)
write_out(as.data.frame(table(reference=factor(d$ref,levels=types),alternative=factor(d$alt,levels=types))),'annotation_cross_tab.csv')
write_out(data.frame(n=nrow(d),disagreement=sum(z0!=z1),disagreement_fraction=mean(z0!=z1)),'annotation_agreement.csv')
# Prespecified spatial tiles; leave one tile out. Exclude a 35-um buffer from calibration.
# These are within-slide held-out regions, NOT independent patients.
radius <- 35; tile_size <- 1000; min_tile <- 500; min_train <- 30; min_n <- 30; min_e <- 20; delta <- .25; eps <- .5
bx <- floor(d$x/tile_size); by <- floor(d$y/tile_size); tile <- paste(bx,by,sep='_')
blocks <- split(seq_len(nrow(d)),tile); outputs <- list(); foldqc <- list(); matrices <- list(); h <- 0L
for(nm in names(blocks)) {
 te <- blocks[[nm]]; ix <- bx[te[1]]; iy <- by[te[1]]
 # no test alternative label is used in estimation of Q or uniform baseline
 tr <- which(!(d$x >= ix*tile_size-radius & d$x < (ix+1)*tile_size+radius & d$y >= iy*tile_size-radius & d$y < (iy+1)*tile_size+radius))
 ntrain <- tabulate(z0[tr],nbins=k); ntest <- tabulate(z0[te],nbins=k)
 reason <- if(length(te)<min_tile) 'small_tile' else if(any(ntest>0 & ntrain<min_train)) 'insufficient_calibration_for_test_label' else 'tested'
 fqc <- data.frame(tile=nm,n_test=length(te),n_train=length(tr),status=reason,predicted_disagreement=NA_real_,observed_disagreement=NA_real_,n_pairs=0L)
 if(reason!='tested') {foldqc[[nm]] <- fqc; next}
 C <- matrix(tabulate(z0[tr]+(z1[tr]-1L)*k,nbins=k*k),k,k)
 Q <- diag(k); nz <- ntrain>0; Q[nz,] <- C[nz,,drop=FALSE]/ntrain[nz]
 stopifnot(max(abs(rowSums(Q)-1))<1e-10,all(Q>=0))
 p <- sum(ntest*(1-diag(Q)))/length(te); p <- max(0,min(1,p))
 # Same predicted global disagreement budget for uniform comparator.
 U <- make_Q(k,p)
 ed <- tryCatch(build_edges(d[te,c('x','y')],radius),error=function(e) NULL)
 if(is.null(ed)) {fqc$status <- 'graph_failed'; foldqc[[nm]] <- fqc; next}
 base <- counts(z0[te],ed,k); actual <- counts(z1[te],ed,k)
 pred <- expected_counts(base,Q); uni <- expected_counts(base,U)
 S0 <- score(base$O,base$E,eps); S1 <- score(actual$O,actual$E,eps)
 ST <- score(pred$O,pred$E,eps); SU <- score(uni$O,uni$E,eps)
 pp <- which(upper.tri(S0),arr.ind=TRUE); a <- pp[,1]; b <- pp[,2]
 eligible <- abs(S0[pp])>=delta & base$E[pp]>=min_e & ntest[a]>=min_n & ntest[b]>=min_n
 use <- which(eligible); fqc$predicted_disagreement <- p; fqc$observed_disagreement <- mean(z0[te]!=z1[te]); fqc$n_pairs <- length(use); foldqc[[nm]] <- fqc
 if(!length(use)) next
 pp <- pp[use,,drop=FALSE]; a <- pp[,1]; b <- pp[,2]; h <- h+1L
 retained <- function(S,E) sign(S0[pp])*S[pp]>=delta & E[pp]>=min_e
 outputs[[h]] <- data.frame(tile=nm,type_a=types[a],type_b=types[b],n_ref_a=ntest[a],n_ref_b=ntest[b],score_reference=S0[pp],score_observed_alt=S1[pp],score_targeted=ST[pp],score_uniform=SU[pp],expected_reference=base$E[pp],expected_observed_alt=actual$E[pp],expected_targeted=pred$E[pp],expected_uniform=uni$E[pp],observed_retained=retained(S1,actual$E),targeted_retained=retained(ST,pred$E),uniform_retained=retained(SU,uni$E),error_targeted=abs(ST[pp]-S1[pp]),error_uniform=abs(SU[pp]-S1[pp]),error_no_change=abs(S0[pp]-S1[pp]),observed_support_ok=actual$E[pp]>=min_e)
 matrices[[h]] <- data.frame(tile=nm,reference=rep(types,k),alternative=rep(types,each=k),calibration_count=as.vector(C),Q=as.vector(Q))
 cat('Completed tile',nm,'with',length(use),'eligible pairs\n'); flush.console()
}
write_out(do.call(rbind,foldqc),'fold_QC.csv')
if(!length(outputs)) stop('No evaluable tiles. Inspect fold_QC.csv.')
r <- do.call(rbind,outputs); write_out(r,'heldout_associations.csv'); write_out(do.call(rbind,matrices),'calibration_Q.csv')
summ <- function(x) data.frame(n_pairs=nrow(x),MAE_targeted=mean(x$error_targeted),MAE_uniform=mean(x$error_uniform),MAE_no_change=mean(x$error_no_change),fraction_targeted_better_uniform=mean(x$error_targeted<x$error_uniform),fraction_targeted_better_no_change=mean(x$error_targeted<x$error_no_change),n_observed_failure=sum(!x$observed_retained),n_predicted_failure=sum(!x$targeted_retained),n_observed_support_failure=sum(!x$observed_support_ok),accuracy_targeted=mean(x$targeted_retained==x$observed_retained),accuracy_uniform=mean(x$uniform_retained==x$observed_retained),accuracy_no_change=mean(x$observed_retained))
bytile <- do.call(rbind,lapply(split(r,r$tile),function(x)cbind(tile=x$tile[1],summ(x))))
write_out(bytile,'summary_by_tile.csv'); summary <- summ(r); write_out(summary,'summary_pooled.csv'); print(summary)
writeLines(c('STHELAR lung_s1: reference versus SingleR annotation disagreement, not ground-truth error.', 'Leave-one-1mm-tile-out calibration with 35um buffer; fixed test graph, no test alternative labels in Q.', 'Same predicted global disagreement for uniform comparator. No-change comparator included.', 'Unsmoothed row frequencies; absent calibration rows use identity only when absent in test reference.', 'Retained Other; missing paired labels excluded; QC reported.', 'Scores based on expected count ratios; observed alternative is one realization, not MC expectation.', 'Pairwise records correlated; no P values; within-slide folds not independent patients.',capture.output(sessionInfo())),file.path(out,'day6_log.txt'))
