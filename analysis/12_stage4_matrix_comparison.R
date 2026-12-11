# Exact equivalence: cell-level probabilities vs aggregated class-level counts.
# Run separately from figure script. No modifications to the package or existing results.
stopifnot(requireNamespace('dbscan',quietly=TRUE),requireNamespace('Matrix',quietly=TRUE))
out <- 'stage4_matrix_comparison';dir.create(out,showWarnings=FALSE)
set.seed(42)
make_data <- function(n){x<-runif(n,0,1000);y<-runif(n,0,1000);a<-runif(n);w1<-ifelse(x<500,.72,.08);w2<-ifelse(x<500,.96,.20);data.frame(x=x*sqrt(n/5000),y=y*sqrt(n/5000),cell_type=c('A','B','C')[1L+(a>w1)+(a>w2)])}
run <- function(d,name){n<-nrow(d);z<-match(d$cell_type,sort(unique(d$cell_type)));k<-max(z)
 nb<-dbscan::frNN(as.matrix(d[,c('x','y')]),eps=35,sort=FALSE)$id
 i<-rep(seq_len(n),lengths(nb));j<-unlist(nb,use.names=FALSE);keep<-i<j;ii<-c(i[keep],j[keep]);jj<-c(j[keep],i[keep]);stopifnot(length(ii)>0)
 A<-Matrix::sparseMatrix(i=ii,j=jj,x=rep(1,length(ii)),dims=c(n,n));stopifnot(all(ii!=jj))
 H<-matrix(0,n,k);H[cbind(seq_len(n),z)]<-1
 # E uses ordered distinct-cell pairs, not an outer product that includes self-pairs.
 m<-length(ii);scale<-m/(as.double(n)*(n-1));nk<-colSums(H)
 O<-matrix(tabulate(z[ii]+(z[jj]-1L)*k,nbins=k*k),k,k);E<-scale*(tcrossprod(nk)-diag(nk,nrow=k));
 qs<-lapply(c(.01,.05,.10,.20),function(p){q<-matrix(p/(k-1),k,k);diag(q)<-1-p;q})
 direct<-function(q){P<-H%*%q;list(O=crossprod(P,as.matrix(A%*%P)),E=scale*(tcrossprod(colSums(P))-crossprod(P)))}
 agg<-function(q)list(O=crossprod(q,O%*%q),E=crossprod(q,E%*%q))
 score<-function(a)log2((a$O+.5)/(a$E+.5))
 checks<-do.call(rbind,lapply(seq_along(qs),function(j){a<-direct(qs[[j]]);b<-agg(qs[[j]]);data.frame(dataset=name,n_cells=n,n_types=k,directed_edges=m,p=c(.01,.05,.10,.20)[j],max_O_diff=max(abs(a$O-b$O)),max_E_diff=max(abs(a$E-b$E)),max_score_diff=max(abs(score(a)-score(b))),scaled_O_diff=max(abs(a$O-b$O))/max(1,max(abs(a$O))),scaled_E_diff=max(abs(a$E-b$E))/max(1,max(abs(a$E))))}))
 stopifnot(all(checks$scaled_O_diff<1e-9),all(checks$scaled_E_diff<1e-9),all(checks$max_score_diff<1e-8))
 # Both methods share the same graph, precomputation excluded. Direct includes P=HQ.
 # Aggregate repeated to avoid the millisecond timer floor; no speed ratio if zero.
 times<-do.call(rbind,lapply(1:3,function(r){gc();td<-system.time(for(a in 1:3) invisible(lapply(qs,direct)))[['elapsed']]/3;gc();ta<-system.time(for(a in 1:1000) invisible(lapply(qs,agg)))[['elapsed']]/1000;data.frame(dataset=name,n_cells=n,repeat_id=r,direct_grid_seconds=td,aggregated_grid_seconds=ta,speedup=if(ta>0) td/ta else NA_real_)}))
 list(checks=checks,timing=times)
}
a<-lapply(c(5000L,20000L,100000L),function(n)run(make_data(n),paste0('simulation_',n)))
roi<-read.csv('day2_data/xenium_r1_ROI.csv');a[[4]]<-run(roi,'Xenium_ROI')
write.csv(do.call(rbind,lapply(a,`[[`,'checks')),file.path(out,'matrix_equivalence.csv'),row.names=FALSE)
write.csv(do.call(rbind,lapply(a,`[[`,'timing')),file.path(out,'matrix_timing.csv'),row.names=FALSE)
writeLines(c('Equivalent mean-count estimands on fixed graphs, with independent label draws.','Both methods use the same graph and transition matrices; setup excluded.','Direct computation is a mathematical baseline, not a benchmark of TACCO or nichefinder software.','Four uniform probabilities; three timing repetitions; no confidence intervals or simulated distributions.','Aggregate grid repeated 1000 times, direct grid repeated 3 times; per-grid elapsed time reported.',capture.output(sessionInfo())),file.path(out,'matrix_log.txt'))
cat('PASS: cell-level and aggregated matrix equivalence\n')
