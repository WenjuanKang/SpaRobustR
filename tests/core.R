library(SpaRobustR)
b <- sr_prepare(sr_simulate(500,42),80)
q <- sr_uniform(b$types,0)
z <- sr_predict(b,q)
stopifnot(isTRUE(all.equal(z$O,b$O)),isTRUE(all.equal(z$E,b$E)),z$global_disagreement==0)
stopifnot(sum(b$O)==b$n_edges,abs(sum(b$E)-b$n_edges)<1e-8)
# Row name ordering is explicit.
q <- sr_uniform(b$types,.1)
stopifnot(isTRUE(all.equal(sr_predict(b,q),sr_predict(b,q[rev(rownames(q)),,drop=FALSE]))))
stopifnot(abs(sr_predict(b,q)$global_disagreement-.1)<1e-12)
# Rectangular transfer and exact enumeration of every possible relabeling.
d <- data.frame(x=c(0,1,2),y=c(0,0,0),cell_type=c("A","B","A"))
b2 <- sr_prepare(d,1.1)
q2 <- matrix(c(.7,.2,.1,.1,.3,.6),2,3,byrow=TRUE,dimnames=list(c("A","B"),c("A","B","C")))
pr <- sr_predict(b2,q2)
O <- E <- matrix(0,3,3)
lab <- expand.grid(1:3,1:3,1:3)
for(i in seq_len(nrow(lab))) {
 zz <- as.integer(unlist(lab[i,],use.names=FALSE)); w <- prod(q2[cbind(c(1,2,1),zz)])
 nk <- tabulate(zz,3); M <- matrix(0,3,3)
 for(e in list(c(1,2),c(2,1),c(2,3),c(3,2))) M[zz[e[1]],zz[e[2]]] <- M[zz[e[1]],zz[e[2]]]+1
 O <- O+w*M; E <- E+w*4/6*(tcrossprod(nk)-diag(nk,nrow=3))
}
stopifnot(max(abs(O-pr$O))<1e-12,max(abs(E-pr$E))<1e-12)
# Explicit error paths and exact frontier cases.
stopifnot(inherits(try(sr_predict(b,q*2),silent=TRUE),"try-error"))
d$sample_id <- c("s1","s1","s2")
stopifnot(inherits(try(sr_prepare(d,1.1),silent=TRUE),"try-error"))
f <- sr_frontier(b); stopifnot(nrow(f)==21,all(f$domain_max<=.2))
f2 <- sr_frontier(b,directions=data.frame(from="A",to="B"),include_uniform=FALSE)
stopifnot(nrow(f2)==3,all(f2$scenario=="A -> B"))
root <- getFromNamespace("first_negative","SpaRobustR")
stopifnot(abs(root(c(.1,-1,0),.2)-.1)<1e-8,is.na(root(c(.01,-.2,1),.2)),root(c(0,-1,0),.2)==0)
cat("PASS: package core tests
")
