# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
# How NumPy orders the additions of a float sum, written out as a model in plain Python and
# checked against NumPy itself, bit for bit, on random views and on big ones. It is how the
# rule that `reduce` follows in src/nimarray/backends/cpu.nim was found. The model is run
# twice: without gathering (runs are added where they lie) and with it (runs that do not
# follow each other in memory are copied into a row of up to 8192 items, then added in pairs).
# Run: uv run summation.py [trials]   It writes summation.json beside itself.
import json, os, sys
import numpy as np


def pw(a):
    # NumPy's pairwise sum of one run: in order under 8 items, eight running sums up to 128,
    # halves beyond that
    n=len(a)
    if n<8:
        r=0.0
        for x in a: r+=x
        return r
    if n<=128:
        r=[a[j] for j in range(8)]
        i=8
        while i < n-(n%8):
            for j in range(8): r[j]+=a[i+j]
            i+=8
        res=((r[0]+r[1])+(r[2]+r[3]))+((r[4]+r[5])+(r[6]+r[7]))
        while i<n:
            res+=a[i]; i+=1
        return res
    n2=n//2; n2-=n2%8
    return pw(a[:n2])+pw(a[n2:])

def model(a, axes, gather, BUF=8192):
    # the sum of the view `a` over `axes`, adding in the order NumPy's iterator would
    nd=a.ndim
    isz=a.itemsize
    st=[s//isz for s in a.strides]
    red=[k in axes for k in range(nd)]
    st=[0 if a.shape[k]==1 else st[k] for k in range(nd)]
    os_=[0]*nd; step=1
    for k in range(nd-1,-1,-1):
        if not red[k]:
            os_[k]=step if a.shape[k]!=1 else 0; step*=a.shape[k]
    order=[nd-1-k for k in range(nd)]
    for o in range(1,nd):
        ax=order[o]; mine=abs(st[ax]); place=o
        for i in range(o-1,-1,-1):
            th=abs(st[order[i]])
            if mine!=0 and th!=0:
                if th<=mine: break
                place=i
        order[place+1:o+1]=order[place:o]; order[place]=ax
    dims=[]  # (len, si, so) inner first
    for ax in order:
        L,si,so=a.shape[ax],st[ax],os_[ax]
        if dims:
            n0,s0,o0=dims[-1]
            fi=(n0==1 and s0==0) or (L==1 and si==0) or s0*n0==si
            fo=(n0==1 and o0==0) or (L==1 and so==0) or o0*n0==so
            if fi and fo:
                dims[-1]=(n0*L, si if s0==0 else s0, so if o0==0 else o0); continue
        dims.append((L,si,so))
    if not dims: dims=[(1,0,0)]
    root=a
    while root.base is not None: root=root.base
    raw=root.reshape(-1) if root.flags.c_contiguous else None
    off=(a.__array_interface__['data'][0]-root.__array_interface__['data'][0])//isz
    outn=int(np.prod([a.shape[k] for k in range(nd) if not red[k]],dtype=int))
    out=[0.0]*outn
    # how many leading (inner) dims form the gathered core
    core=1
    if gather:
        size=dims[0][0]
        while core<len(dims) and dims[0][2]==0 and dims[core][2]==0 and size*dims[core][0]<=BUF:
            size*=dims[core][0]; core+=1
    def positions(ds):
        # iteration order: last of ds is outermost
        res=[(0,0)]
        for (L,si,so) in reversed(ds):
            res=[(p+i*si,q+i*so) for (p,q) in res for i in range(L)]
        return res
    inner=dims[:core]; outer=dims[core:]
    chunk=1
    if gather and dims[0][2]==0 and outer and outer[0][2]==0:
        size=1
        for d in inner: size*=d[0]
        chunk=max(BUF//size,1)
    if chunk>1:
        L,si,so=outer[0]; rest=outer[1:]
        for (p0,q0) in positions(rest):
            i=0
            while i<L:
                m=min(chunk,L-i)
                vals=[raw[off+p0+(i+t)*si+p] for t in range(m) for (p,_) in positions(inner)]
                out[q0]=out[q0]+pw(vals)
                i+=m
        shape=[a.shape[k] for k in range(nd) if not red[k]]
        return np.array(out).reshape(shape)
    for (p0,q0) in positions(outer):
        if inner[0][2]==0 and all(d[2]==0 for d in inner):
            vals=[raw[off+p0+p] for (p,_) in positions(inner)]
            out[q0]=out[q0]+pw(vals)
        else:
            for (p,q) in positions(inner):
                out[q0+q]=out[q0+q]+raw[off+p0+p]
    shape=[a.shape[k] for k in range(nd) if not red[k]]
    return np.array(out).reshape(shape)

r=np.random.RandomState(7)
bad={False:0,True:0}; tot=0
examples=[]
for trial in range(int(sys.argv[1]) if len(sys.argv)>1 else 3000):
    nd=r.randint(1,5)
    shape=tuple(int(x) for x in r.randint(1,[40,14,9,7][nd-1]+1,size=nd))
    base=(r.random_sample(shape)*4-2)*10.0**r.randint(-3,4,size=shape)
    a=base
    ops=[]
    for _ in range(r.randint(0,3)):
        k=r.randint(0,4)
        if k==0: a=a.transpose(r.permutation(a.ndim)); ops.append('T')
        elif k==1:
            ax=r.randint(0,a.ndim); sl=[slice(None)]*a.ndim; sl[ax]=slice(None,None,-1); a=a[tuple(sl)]; ops.append(f'rev{ax}')
        elif k==2:
            ax=r.randint(0,a.ndim); sl=[slice(None)]*a.ndim; sl[ax]=slice(None,None,2); a=a[tuple(sl)]; ops.append(f'step{ax}')
        else:
            ax=r.randint(0,a.ndim); sl=[slice(None)]*a.ndim; sl[ax]=slice(1,None); a=a[tuple(sl)]; ops.append(f'tail{ax}')
    if a.size==0: continue
    k=r.randint(0,a.ndim+1)
    axes=tuple(sorted(r.permutation(a.ndim)[:k].tolist())) if k else tuple(range(a.ndim))
    want=np.sum(a,axis=axes)
    tot+=1
    for g in (False,True):
        got=model(a,axes,g)
        if not np.array_equal(np.asarray(want).view(np.uint64),got.view(np.uint64)):
            bad[g]+=1
            if g and len(examples)<8: examples.append((a.shape,[s//8 for s in a.strides],axes,ops))
r=np.random.RandomState(3)
bigbad=0;bigtot=0
for shape,view in [((3,5000),'rev0'),((5000,3),'rev0'),((40,300),'step0'),((300,40),'step1'),((30,30,30),'rev1'),((9000,2),'rev0'),((2,9000),'step1'),((100,100),'T'),((3,4096),'rev0'),((2,4096),'rev0'),((2,4097),'rev0'),((17,500),'step1'),((17,500),'rev0'),((20000,),'rev0'),((4,3,1000),'rev1'),((4,3,1000),'rev0')]:
    base=(r.random_sample(shape)*4-2)
    a=base
    if view=='T': a=a.T
    else:
        ax=int(view[-1]); sl=[slice(None)]*a.ndim
        sl[ax]=slice(None,None,-1) if view.startswith('rev') else slice(None,None,2)
        a=a[tuple(sl)]
    for axes in [tuple(range(a.ndim))]+[(k,) for k in range(a.ndim)]+([(0,1),(1,2),(0,2)] if a.ndim==3 else []):
        want=np.sum(a,axis=axes); got=model(a,axes,True); bigtot+=1
        if not np.array_equal(np.asarray(want).view(np.uint64),got.view(np.uint64)):
            bigbad+=1; print("BAD",shape,view,axes)

result={"about":"What summation.py found: how many random views (and how many big ones) the model of NumPy's summation order matches bit for bit, without and with gathering.",
        "numpy":np.__version__,"views":tot,"differ_without_gathering":bad[False],"differ_with_gathering":bad[True],
        "big_cases":bigtot,"big_differ":bigbad,
        "examples_that_need_more":[{"shape":list(e[0]),"strides":e[1],"axes":list(e[2]),"views":e[3]} for e in examples]}
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"summation.json"),"w") as f:
    json.dump(result,f,indent=1); f.write("\n")
print(result)
