# Run from existing project root after installing candidate into stage2_library.
.libPaths(c(normalizePath("stage2_library"),.libPaths()))
library(SpaRobustR)
out <- "stage2_results"; dir.create(out,showWarnings=FALSE)
legacy <- read.csv("day3_results/analytic_frontiers_fast.csv",stringsAsFactors=FALSE)
d <- read.csv("day2_data/xenium_r1_ROI.csv",stringsAsFactors=FALSE,colClasses=c(cell_id="character"))
b <- sr_prepare(d,35); new <- sr_frontier(b)
keys <- c("type_a","type_b","scenario")
stopifnot(nrow(legacy)==nrow(new),!anyDuplicated(legacy[keys]),!anyDuplicated(new[keys]))
j <- merge(legacy,new,by=keys,suffixes=c(".old",".new")); stopifnot(nrow(j)==nrow(legacy))
fields <- setdiff(names(legacy),keys)
qc <- do.call(rbind,lapply(fields,function(nm){
 a <- j[[paste0(nm,".old")]]; b <- j[[paste0(nm,".new")]]
 if(is.numeric(a)&&is.numeric(b)){
  keep <- is.finite(a)&is.finite(b); diff <- if(any(keep)) max(abs(a[keep]-b[keep])) else 0
  ok <- identical(is.na(a),is.na(b))&&all(is.finite(a)==is.finite(b))&&all(abs(a[keep]-b[keep])<=1e-8*pmax(1,abs(a[keep])))
 } else {diff <- NA_real_; ok <- identical(as.character(a),as.character(b))}
 data.frame(field=nm,pass=ok,max_abs_difference=diff)
}))
write.csv(qc,file.path(out,"package_ROI_equivalence.csv"),row.names=FALSE)
writeLines(c(paste("Rows:",nrow(j)),paste("Version:",packageVersion("SpaRobustR")),capture.output(sessionInfo())),file.path(out,"package_session.txt"))
print(qc); stopifnot(all(qc$pass)); cat("PASS: package ROI regression
")
