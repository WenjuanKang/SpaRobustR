# SpaRobustR Day 4: matched-workload analytical vs Monte Carlo benchmark.
# Run from the existing project root: Rscript 06_day4_benchmark.R
# All files are saved in day4_results/. No previous results are overwritten.
source('03_analytic_frontier.R')
stopifnot(requireNamespace('dbscan',quietly=TRUE))
dir.create('day4_results',showWarnings=FALSE)
out <- 'day4_results'
B <- 100L
repeats <- 3L
levels <- c(.01,.05,.10,.20)
analytic_reps <- 200L
radius <- 35
# Synthetic density held constant by scaling tissue width with sqrt(N).
make_sim <- function(n) {
  d <- simulate_cells(n=n,seed=42L)
  d$x <- d$x*sqrt(n/5000); d$y <- d$y*sqrt(n/5000)
  d
}
run_bench <- function(d, dataset, from=NULL,to=NULL) {
  types <- sort(unique(d$cell_type)); k <- length(types)
  z <- match(d$cell_type,types)
  gt <- system.time({ e <- build_edges(d,radius); base <- counts(z,e,k) })[['elapsed']]
  pp <- which(upper.tri(base$O),arr.ind=TRUE)
  eligible <- abs(score(base$O,base$E)[pp])>=.25 & base$E[pp]>=20
  direction <- if(is.null(from)) make_direction(base$n) else
    make_direction(base$n,match(from,types),match(to,types))
  scenario <- if(is.null(from)) 'uniform' else paste(from,to,sep=' -> ')
  pgrid <- levels[levels<=direction$cap+1e-12]
  Qs <- lapply(pgrid,function(p) diag(k)+p*direction$H)
  stopifnot(length(Qs)>0,all(vapply(Qs,function(Q) min(Q)>=-1e-12 && max(abs(rowSums(Q)-1))<1e-10,logical(1))))
  Qs <- lapply(Qs,function(Q) { Q[Q<0] <- 0; Q/rowSums(Q) })
  analytic <- function() lapply(Qs,function(Q) expected_counts(base,Q))
  truth <- analytic()
  timings <- list(); errors <- list(); ix <- 0L
  for(r in seq_len(repeats)) {
    # Batch small analytic operations to avoid timer rounding to zero.
    at <- system.time(for(j in seq_len(analytic_reps)) invisible(analytic()))[['elapsed']]/analytic_reps
    set.seed(4200L+r)
    mt <- system.time({
      mc <- lapply(Qs,function(Q) {
        O <- E <- matrix(0,k,k)
        for(b in seq_len(B)) {
          cc <- counts(relabel(z,Q),e,k)
          O <- O+cc$O; E <- E+cc$E
        }
        list(O=O/B,E=E/B)
      })
    })[['elapsed']]
    timings[[r]] <- data.frame(dataset=dataset,scenario=scenario,n_cells=nrow(d),n_types=k,
      directed_edges=length(e$i),n_levels=length(pgrid),MC_reps=B,repeat_id=r,
      graph_seconds=gt,analytic_grid_seconds=at,MC_grid_seconds=mt,
      speedup=if(at>0) mt/at else NA_real_)
    for(j in seq_along(pgrid)) {
      a <- truth[[j]]; m <- mc[[j]]
      sa <- score(a$O,a$E)[pp]; sm <- score(m$O,m$E)[pp]
      ix <- ix+1L
      errors[[ix]] <- data.frame(dataset=dataset,scenario=scenario,repeat_id=r,p=pgrid[j],
        type_a=types[pp[,1]],type_b=types[pp[,2]],eligible=eligible,
        analytic_O=a$O[pp],MC_O=m$O[pp],analytic_E=a$E[pp],MC_E=m$E[pp],
        analytic_score=sa,MC_score=sm,abs_error=abs(sa-sm))
    }
  }
  ans <- list(timing=do.call(rbind,timings),errors=do.call(rbind,errors))
  cat('\nCompleted:',dataset,scenario,'\n'); print(ans$timing)
  ans
}
# One process, no parallel workers. Run each scenario separately.
all <- list()
for(n in c(5000L,20000L,100000L)) {
  all[[length(all)+1L]] <- run_bench(make_sim(n),paste0('simulation_',n))
}
d <- read.csv('day2_data/xenium_r1_ROI.csv',stringsAsFactors=FALSE)
all[[length(all)+1L]] <- run_bench(d,'Xenium_ROI')
all[[length(all)+1L]] <- run_bench(d,'Xenium_ROI','Invasive_Tumor','DCIS_2')
tm <- do.call(rbind,lapply(all,`[[`,'timing'))
er <- do.call(rbind,lapply(all,`[[`,'errors'))
write.csv(tm,file.path(out,'benchmark_timing.csv'),row.names=FALSE)
write.csv(er,file.path(out,'benchmark_accuracy.csv'),row.names=FALSE)
summ <- do.call(rbind,lapply(split(tm,list(tm$dataset,tm$scenario),drop=TRUE),function(a) {
  data.frame(dataset=a$dataset[1],scenario=a$scenario[1],n_cells=a$n_cells[1],n_types=a$n_types[1],
    directed_edges=a$directed_edges[1],n_levels=a$n_levels[1],MC_reps=a$MC_reps[1],
    analytic_median_s=median(a$analytic_grid_seconds),MC_median_s=median(a$MC_grid_seconds),
    median_speedup=if(all(is.na(a$speedup))) NA_real_ else median(a$speedup,na.rm=TRUE))
}))
write.csv(summ,file.path(out,'benchmark_summary.csv'),row.names=FALSE)
a <- er[er$eligible,]
acc <- do.call(rbind,lapply(split(a,list(a$dataset,a$scenario),drop=TRUE),function(x) {
  data.frame(dataset=x$dataset[1],scenario=x$scenario[1],n_comparisons=nrow(x),
    median_abs_error=median(x$abs_error),p95_abs_error=unname(quantile(x$abs_error,.95)),
    max_abs_error=max(x$abs_error),RMSE=sqrt(mean(x$abs_error^2)))
}))
write.csv(acc,file.path(out,'accuracy_summary.csv'),row.names=FALSE)
print(summ); print(acc)
# Diagnostic only: compare possible barcode conventions without selecting a mapping.
if(requireNamespace('readxl',quietly=TRUE)) {
  alt <- readxl::read_excel('day2_data/Cell_Barcode_Type_Matrices.xlsx',
    sheet='Xenium R1 Fig 3 (unsupervised)',col_types='text')
  full <- read.csv('day2_data/xenium_r1_cells.csv',colClasses=c(cell_id='character'))
  aid <- trimws(as.character(alt$Barcode)); ids <- trimws(full$cell_id)
  shift <- suppressWarnings(as.numeric(aid))+1
  valid <- !is.na(aid) & nzchar(aid)
  m0 <- valid & aid %in% ids
  m1 <- valid & is.finite(shift) & as.character(shift) %in% ids
  qc <- data.frame(n_reference=length(ids),n_alternative=length(aid),missing=sum(!valid),
    duplicated=sum(duplicated(aid[valid])),direct_matches=sum(m0),plus1_matches=sum(m1),
    direct_fraction=mean(m0),plus1_fraction=mean(m1))
  write.csv(qc,file.path(out,'alternative_barcode_QC.csv'),row.names=FALSE)
  write.csv(as.data.frame(table(alt$ident,useNA='ifany')),file.path(out,'alternative_label_counts.csv'),row.names=FALSE)
  writeLines(c('No ID mapping selected; overlap alone cannot establish correspondence.',
    'Reference ID range:',capture.output(range(as.numeric(ids))),
    'Alternative ID range:',capture.output(range(suppressWarnings(as.numeric(aid)),na.rm=TRUE))),file.path(out,'alternative_barcode_notes.txt'))
  print(qc)
}
writeLines(c('Matched workload: same fixed graph, Q matrices and error levels.',
  'Analytical estimand: log ratio of expected counts; MC estimator: log ratio of sample mean counts.',
  'Graph construction is excluded from both grid timings and recorded separately.',
  'MC timing includes label draws and edge recounts; analytical timing includes matrix transformations.',
  'Speedup is for mean-count grid evaluation only, not for probability distributions or confidence intervals.',
  capture.output(sessionInfo())),file.path(out,'benchmark_log.txt'))
cat('\nDay 4 benchmark completed.\n')
