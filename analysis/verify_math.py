"""Independent Python check of mathematical identities; NOT an R runtime test."""
import itertools
import numpy as np
from scipy.spatial import cKDTree
from pathlib import Path
import csv
out = Path(__file__).resolve().parent

def counts(z, i, j, k):
    n = len(z)
    O = np.bincount(z[i]*k+z[j],minlength=k*k).reshape(k,k)
    nk = np.bincount(z,minlength=k).astype(float)
    E = len(i)/(n*(n-1))*(np.outer(nk,nk)-np.diag(nk))
    return O,E

def score(O,E): return np.log2((O+.5)/(E+.5))
def Qmat(k,p,target=None):
    if target is None:
        Q=np.full((k,k),p/(k-1)); np.fill_diagonal(Q,1-p)
    else:
        Q=np.eye(k); a,b=target; Q[a,a]=Q[b,b]=1-p; Q[a,b]=Q[b,a]=p
    return Q
# Exhaustively enumerate all possible labels of four vertices, with shared edges.
z=np.array([0,0,1,2]); i=np.array([0,1,1,2,1,3]); j=np.array([1,0,2,1,3,1]); k=3
O,E=counts(z,i,j,k); Q=Qmat(k,.17)
O1=np.zeros((k,k)); E1=O1.copy()
for labels in itertools.product(range(k),repeat=len(z)):
    zz=np.array(labels); w=Q[z,zz].prod(); a,b=counts(zz,i,j,k); O1+=w*a; E1+=w*b
err_O=np.max(abs(Q.T@O@Q-O1)); err_E=np.max(abs(Q.T@E@Q-E1))
assert err_O<1e-10 and err_E<1e-10
# Separate simulated spatial pilot, not identical random stream to R.
rng=np.random.default_rng(42); n=5000; xy=rng.uniform(0,1000,(n,2)); x=xy[:,0]; u=rng.random(n)
a=np.where(x<500,.72,.08); b=np.where(x<500,.24,.12); z=(u>a).astype(int)+(u>a+b).astype(int)
pairs=cKDTree(xy).query_pairs(35,output_type='ndarray'); i=np.r_[pairs[:,0],pairs[:,1]]; j=np.r_[pairs[:,1],pairs[:,0]]
O,E=counts(z,i,j,k); s0=score(O,E); B=100; rows=[]
for model,target in [('uniform',None),('targeted',(0,1))]:
    for p in [0,.01,.05,.1,.15,.2]:
        Q=Qmat(k,p,target); ana=score(Q.T@O@Q,Q.T@E@Q); oo=[]; ee=[]; ss=[]; flips=[]
        for _ in range(B):
            zz=(rng.random(n)[:,None]>np.cumsum(Q[z],axis=1)[:,:-1]).sum(axis=1)
            c,d=counts(zz,i,j,k); oo.append(c); ee.append(d); s=score(c,d); s[d<20]=np.nan; ss.append(s); flips.append(np.mean(z!=zz))
        ss=np.array(ss); ret=np.mean(np.sign(s0)*ss>=.25,axis=0); ratio=score(np.mean(oo,axis=0),np.mean(ee,axis=0))
        for a,b in [(0,1),(0,2),(1,2)]:
            eligible=E[a,b]>=20 and abs(s0[a,b])>=.25
            rows.append(dict(model=model,p=p,pair='ABC'[a]+' / '+'ABC'[b],original_score=s0[a,b],eligible=eligible,analytic_score=ana[a,b],mc_ratio_of_means=ratio[a,b],retention=ret[a,b] if eligible else '',realized_flip=np.mean(flips),absolute_error=abs(ana[a,b]-ratio[a,b])))
with (out/'python_simulation_check.csv').open('w') as f:
    w=csv.DictWriter(f,fieldnames=rows[0]); w.writeheader(); w.writerows(rows)
msg=f'Exhaustive 4-node check: max absolute O error={err_O:.3g}, E error={err_E:.3g}\nSynthetic 5000 cells, {len(pairs)} undirected edges, B={B}. Median absolute log2-ratio discrepancy={np.median([r["absolute_error"] for r in rows]):.5f}; max={max(r["absolute_error"] for r in rows):.5f}.\n'
for r in rows:
    if r['p']==.2: msg+=f'{r["model"]:8} {r["pair"]}: original {r["original_score"]:.3f}, analytic {r["analytic_score"]:.3f}, retention {r["retention"]}\n'
(out/'math_check.txt').write_text(msg); print(msg)
