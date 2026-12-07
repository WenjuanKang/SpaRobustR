source('03_analytic_frontier.R')
stopifnot(abs(first_negative(c(.1,-1,0),.2)-.1)<1e-8)
stopifnot(is.na(first_negative(c(.01,-.2,1),.2))) # touches zero only
stopifnot(abs(first_negative(c(.015,-.4,1),.5)-( .4-sqrt(.16-.06))/2)<1e-8)
stopifnot(is.na(first_negative(c(.3,-1,0),.2)))
stopifnot(first_negative(c(0,-1,0),.2)==0)
base <- list(O=matrix(c(8,2,2,6),2),E=matrix(c(5,5,5,3),2),n=c(6,4))
for(i in 1:2) {
 d <- make_direction(base$n,i,3-i); H <- d$H; t <- min(.1,d$cap); Q <- diag(2)+t*H
 stopifnot(all(Q>=0),max(abs(rowSums(Q)-1))<1e-10,abs(sum(base$n/sum(base$n)*(1-diag(Q)))-t)<1e-10)
 co <- coef_mat(base$O,H); calc <- co[[1]]+t*co[[2]]+t^2*co[[3]]
 stopifnot(max(abs(calc-crossprod(Q,base$O%*%Q)))<1e-10)
}
cat('Frontier tests passed\n')
