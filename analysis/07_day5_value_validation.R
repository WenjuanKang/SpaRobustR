# SpaRobustR Day 5: scenario-specific value and model-misspecification stress test
# Run from project root. Existing files are not modified. R >= 4.3; dbscan only.
source('03_analytic_frontier.R')
stopifnot(requireNamespace('dbscan',quietly=TRUE))
out <- 'day5_results'; dir.create(out,showWarnings=FALSE)
B <- 100L; radius <- 35; delta <- .25; eps <- .5; min_expected <- 20
source_rates <- c(.05,.10,.20)
# Chosen from related biological labels, NOT inferred error rates.
related <- rbind(c('DCIS_2','Invasive_Tumor'),c('DCIS_1','DCIS_2'),
 c('Invasive_Tumor','Prolif_Invasive_Tumor'),c('Macrophages_1','Macrophages_2'),
 c('CD4+_T_Cells','CD8+_T_Cells'),c('Myoepi_ACTA2+','Myoepi_KRT15+'))
directions <- rbind(related,related[,2:1,drop=FALSE])
write.csv(data.frame(source=directions[,1],target=directions[,2]),file.path(out,'prespecified_directions.csv'),row.names=FALSE)
set.seed(20261207)
run <- function(path,name,do_mc=FALSE) {
 d <- read.csv(path,stringsAsFactors=FALSE,colClasses=c(cell_id='character'))
 stopifnot(all(c('x','y','cell_type','cell_id') %in% names(d)),!anyNA(d$cell_id),!anyDuplicated(d$cell_id),!anyNA(d$cell_type),all(nzchar(d$cell_type)))
 if('sample_id' %in% names(d)) stopifnot(length(unique(d$sample_id))==1,!anyNA(d$sample_id))
 types <- sort(unique(d$cell_type)); k <- length(types); z <- match(d$cell_type,types)
 gt <- system.time({ e <- build_edges(d,radius); base <- counts(z,e,k) })[['elapsed']]
 pp <- which(upper.tri(base$O),arr.ind=TRUE); a <- pp[,1]; b <- pp[,2]
 s0 <- score(base$O,base$E,eps)[pp]; e0 <- base$E[pp]
 eligible <- abs(s0)>=delta & e0>=min_expected & base$n[a]>=30 & base$n[b]>=30
 output <- list(); front <- list(); qc <- list(); ii <- jj <- 0L
 for(i in seq_len(nrow(directions))) {
  f <- match(directions[i,1],types); t <- match(directions[i,2],types)
  if(anyNA(c(f,t))) next
  ix <- which(z==f); nsource <- length(ix)
  # Require sufficient source and target cells for this prespecified test.
  ok <- nsource>=100L && base$n[t]>=30L
  qc[[i]] <- data.frame(dataset=name,source=types[f],target=types[t],n_source=nsource,n_target=base$n[t],tested=ok)
  if(!ok) next
  # Only pairs that can change under this directional scenario.
  affected <- a %in% c(f,t) | b %in% c(f,t)
  third_party <- (a==t | b==t) & !(a==f | b==f)
  use <- which(eligible & affected)
  if(!length(use)) next
  # Thresholds on SOURCE-cell rate, not global rate. Also report global rate.
  H <- matrix(0,k,k); H[f,f] <- -1; H[f,t] <- 1
  oc <- coef_mat(base$O,H); ec <- coef_mat(base$E,H)
  for(frac in c(0,.5,.8)) {
   cut <- pmax(delta,frac*abs(s0[use]))
   fe <- fs <- rep(NA_real_,length(use))
   for(j in seq_along(use)) {
    l <- use[j]; o <- vapply(oc,function(m)m[a[l],b[l]],numeric(1)); ee <- vapply(ec,function(m)m[a[l],b[l]],numeric(1))
    q <- 2^(sign(s0[l])*cut[j]); margin <- sign(s0[l])*(o-q*ee+c(eps*(1-q),0,0))
    fe[j] <- first_negative(margin,.20); fs[j] <- first_negative(ee-c(min_expected,0,0),.20)
   }
   jj <- jj+1L
   front[[jj]] <- data.frame(dataset=name,source=types[f],target=types[t],type_a=types[a[use]],type_b=types[b[use]],third_party=third_party[use],original_score=s0[use],original_expected=e0[use],retained_fraction=frac,effect_cutoff=cut,source_rate_cap=.20,global_rate_cap=.20*nsource/nrow(d),effect_failure_source=fe,effect_failure_global=fe*nsource/nrow(d),support_failure_source=fs,support_failure_global=fs*nsource/nrow(d))
  }
  # A spatially heterogeneous stress scenario: only the left half of source
  # cells can flip, with the same expected GLOBAL rate as the homogeneous Q.
  ix_local <- ix[order(d$x[ix],d$y[ix],d$cell_id[ix])[seq_len(ceiling(nsource/2))]]
  for(rate in source_rates) {
   p <- rate*nsource/nrow(d)
   Q <- diag(k)+rate*H; Qu <- make_Q(k,p)
   aa <- expected_counts(base,Q); uu <- expected_counts(base,Qu)
   sa <- score(aa$O,aa$E,eps)[pp]; su <- score(uu$O,uu$E,eps)[pp]
   sim <- function(local) {
    O <- E <- matrix(0,k,k); retain <- numeric(length(use)); flip <- numeric(B)
    pool <- if(local) ix_local else ix
    prob <- if(local) rate*nsource/length(pool) else rate
    for(rep in seq_len(B)) {
     zz <- z; changed <- pool[runif(length(pool))<prob]; zz[changed] <- t
     cc <- counts(zz,e,k); O <- O+cc$O; E <- E+cc$E
     ss <- score(cc$O,cc$E,eps)[pp][use]; es <- cc$E[pp][use]
     retain <- retain+(sign(s0[use])*ss>=delta & es>=min_expected)
     flip[rep] <- length(changed)/length(z)
    }
    list(score=score(O/B,E/B,eps)[pp][use],E=(E/B)[pp][use],retention=retain/B,flip=mean(flip))
   }
   # Full-section calculations are analytical only to keep runtime manageable.
   modes <- if(do_mc) c('independent','localized') else 'analytical_only'
   for(mode in modes) {
    m <- if(do_mc) sim(mode=='localized') else list(score=rep(NA_real_,length(use)),E=rep(NA_real_,length(use)),retention=rep(NA_real_,length(use)),flip=NA_real_)
    ii <- ii+1L
    output[[ii]] <- data.frame(dataset=name,source=types[f],target=types[t],source_rate=rate,global_rate=p,mode=mode,type_a=types[a[use]],type_b=types[b[use]],third_party=third_party[use],original_score=s0[use],original_expected=e0[use],targeted_score=sa[use],uniform_score=su[use],targeted_expected=aa$E[pp][use],uniform_expected=uu$E[pp][use],MC_score=m$score,MC_expected=m$E,MC_retention=m$retention,realized_global_rate=m$flip,abs_error_targeted=abs(sa[use]-m$score),abs_error_uniform=abs(su[use]-m$score),abs_error_no_change=abs(s0[use]-m$score))
   }
  }
  cat(name,types[f],'->',types[t],'completed\n'); flush.console()
 }
 stopifnot(length(output)>0,length(front)>0)
 list(results=do.call(rbind,output),frontier=do.call(rbind,front),qc=do.call(rbind,qc),graph=data.frame(dataset=name,n_cells=nrow(d),n_types=k,directed_edges=length(e$i),graph_seconds=gt,eligible_pairs=sum(eligible)))
}
roi <- run('day2_data/xenium_r1_ROI.csv','ROI',TRUE)
full <- run('day2_data/xenium_r1_cells.csv','Full_section',FALSE)
res <- rbind(roi$results,full$results)
write.csv(res,file.path(out,'scenario_comparisons.csv'),row.names=FALSE)
write.csv(rbind(roi$frontier,full$frontier),file.path(out,'relative_frontiers.csv'),row.names=FALSE)
write.csv(rbind(roi$qc,full$qc),file.path(out,'scenario_QC.csv'),row.names=FALSE)
write.csv(rbind(roi$graph,full$graph),file.path(out,'graph_QC.csv'),row.names=FALSE)
# Summaries only over affected, baseline-eligible pairs, separately by mode.
# These rows are correlated; no inferential P values are calculated.
mc <- subset(res,mode!='analytical_only')
summarize <- function(x) data.frame(mode=x$mode[1],source_rate=x$source_rate[1],n=nrow(x),
 MAE_targeted=mean(x$abs_error_targeted),MAE_uniform=mean(x$abs_error_uniform),MAE_no_change=mean(x$abs_error_no_change),
 RMSE_targeted=sqrt(mean(x$abs_error_targeted^2)),RMSE_uniform=sqrt(mean(x$abs_error_uniform^2)),
 fraction_targeted_better=mean(x$abs_error_targeted+1e-12<x$abs_error_uniform),
 fraction_tied=mean(abs(x$abs_error_targeted-x$abs_error_uniform)<=1e-12))
su <- do.call(rbind,lapply(split(mc,list(mc$mode,mc$source_rate),drop=TRUE),summarize))
write.csv(su,file.path(out,'value_summary.csv'),row.names=FALSE)
# Per-scenario metrics avoid hiding heterogeneity in a pooled average.
ss <- do.call(rbind,lapply(split(mc,list(mc$mode,mc$source,mc$target,mc$source_rate),drop=TRUE),function(x) cbind(source=x$source[1],target=x$target[1],summarize(x))))
write.csv(ss,file.path(out,'value_by_scenario.csv'),row.names=FALSE)
writeLines(c('Day 5: scenario-specific sensitivity, not true error estimation.',
 'Predetermined label directions; source rates 5/10/20%; global rate = source rate * source fraction.',
 'Uniform baseline matched by expected global rate; no-change baseline also reported.',
 'MC estimates ratio of mean counts; localized scenario deliberately violates homogeneous per-type Q.',
 'Full section overlaps ROI and is not independent validation. No actual alternative annotations are used.',
 'Relative thresholds max(0.25, fraction*abs(original_score)); support failures stored separately.',
 'No p-values for correlated cell-pair rows.',capture.output(sessionInfo())),file.path(out,'day5_log.txt'))
print(su); print(rbind(roi$graph,full$graph)); cat('Day 5 completed\n')
