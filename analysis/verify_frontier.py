"""Independent Python math check, not a test of the R runtime."""
import itertools
import numpy as np
from scipy.spatial import cKDTree
from pathlib import Path
rng=np.random.default_rng(20261207)

def coef(M,H): return np.array([M,H.T@M+M@H,H.T@M@H])
def first(c,cap):
    c=np.asarray(c,float); scale=np.max(abs(c))
    if scale==0:return np.nan
    c=c/scale; cc=c*np.array([1,cap,cap*cap]);
    if c[0]<-1e-10:return 0.
    r=np.polynomial.polynomial.polyroots(cc)
    b=sorted([0.,1.]+[float(x.real) for x in r if abs(x.imag)<1e-8 and 0<x.real<1])
    for l,h in zip(b[:-1],b[1:]):
        if np.polynomial.polynomial.polyval((l+h)/2,cc)<-1e-10:return l*cap
    if np.polynomial.polynomial.polyval(1.,cc)<-1e-10:return cap
    return np.nan
assert abs(first([.1,-1,0],.2)-.1)<1e-10
assert np.isnan(first([.01,-.2,1],.2))
assert abs(first([.015,-.4,1],.5)-(.4-np.sqrt(.10))/2)<1e-10
assert first([0,-1,0],.2)==0
# Compare polynomial and direct matrix transformations on random scenarios.
maxerr=0.; checks=0
for _ in range(100):
    k=5; n=rng.integers(1,500,k); M=rng.uniform(0,100,(k,k)); M=M+M.T
    H=rng.uniform(0,1,(k,k)); np.fill_diagonal(H,0); np.fill_diagonal(H,-H.sum(1)); H/=np.dot(n/n.sum(),-H.diagonal()); cap=min(.2,1/max(-H.diagonal()))
    for t in np.linspace(0,cap,11):
        Q=np.eye(k)+t*H; assert np.min(Q)>-1e-12 and np.allclose(Q.sum(1),1)
        assert np.isclose(np.dot(n/n.sum(),1-Q.diagonal()),t)
        C=coef(M,H); maxerr=max(maxerr,np.max(abs(Q.T@M@Q-(C[0]+t*C[1]+t*t*C[2])))); checks+=1
# dense-grid crosscheck for root finder (grid resolution 1e-5).
maxgrid=0.; ng=0
for _ in range(400):
    c=rng.normal(size=3); c[0]=abs(c[0]); cap=.2; t=first(c,cap)
    grid=np.linspace(0,cap,20001); v=np.polynomial.polynomial.polyval(grid,c); bad=np.flatnonzero(v<0)
    if len(bad):
        assert np.isfinite(t); err=abs(t-grid[bad[0]]); assert err<=1.01e-5; maxgrid=max(maxgrid,err); ng+=1
    elif np.isfinite(t):
        # tiny failure interval between grid points is possible
        assert abs(np.polynomial.polynomial.polyval(t,c))<1e-7
# Example synthetic data, independent from R random stream.
N=5000; xy=rng.uniform(0,1000,(N,2)); w=np.where(xy[:,0,None]<500,[.72,.24,.04],[.08,.12,.80]); z=(rng.random(N)[:,None]>np.cumsum(w,axis=1)).sum(1)
ed=cKDTree(xy).query_pairs(35,output_type='ndarray'); i,j=ed.T; i,j=np.r_[i,j],np.r_[j,i]; n=np.bincount(z,minlength=3); O=np.bincount(z[i]*3+z[j],minlength=9).reshape(3,3); E=len(i)/(N*(N-1))*(np.outer(n,n)-np.diag(n)); s=np.log2((O+.5)/(E+.5)); rows=[]
for a,b in itertools.permutations(range(3),2):
    H=np.zeros((3,3)); H[a,a]=-N/n[a]; H[a,b]=N/n[a]; cap=min(.2,n[a]/N); oc,ec=coef(O,H),coef(E,H)
    for x,y in itertools.combinations(range(3),2):
        sign=np.sign(s[x,y]); q=2**(sign*.25); o,e=oc[:,x,y],ec[:,x,y]
        if abs(s[x,y])<.25 or e[0]<20:continue
        m=sign*(o-q*e+np.array([.5*(1-q),0,0])); t1=first(m,cap); t2=first(e-[20,0,0],cap); t=min([v for v in (t1,t2) if np.isfinite(v)],default=np.nan)
        rows.append((chr(65+x)+chr(65+y),chr(65+a)+'->'+chr(65+b),s[x,y],cap,t))
import csv
with open('python_frontier_example.csv','w') as f:
    wr=csv.writer(f);wr.writerow(['pair','scenario','baseline_score','domain_max','first_failure']);wr.writerows(rows)
report=f'Independent Python validation only\nMatrix polynomial checks: {checks}\nMaximum absolute matrix difference: {maxerr:.3g}\nRandom quadratic grid comparisons: 400 ({ng} grid failures)\nMaximum difference among detected failures: {maxgrid:.3g}\nSynthetic example: {N} cells, {len(i)} directed edges; {len(rows)} eligible pair-scenarios\nR runtime: not tested\n'
Path('frontier_math_check.txt').write_text(report); print(report)
