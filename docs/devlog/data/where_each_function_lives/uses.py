# Who calls what: every mention of one library in another library's Python code. Used by sparse.py.
import ast,os,sys,collections,json,warnings
warnings.filterwarnings('ignore')
import numpy as np
sp=os.path.dirname(os.path.dirname(np.__file__))+'/'
def files(lib):
    for d,_,fs in os.walk(sp+lib):
        if any(x in d for x in('/tests','/_lib/array_api_','/externals','/_external')): continue
        for f in fs:
            if f.endswith('.py') and not f.startswith('test_'): yield os.path.join(d,f)
def dotted(n):
    p=[]
    while isinstance(n,ast.Attribute): p.append(n.attr); n=n.value
    if isinstance(n,ast.Name): p.append(n.id); return p[::-1]
def scan(lib,target):
    out=collections.defaultdict(lambda:collections.defaultdict(int))
    for f in files(lib):
        t=ast.parse(open(f).read()); al={}; rel=f[len(sp)+len(lib)+1:]
        pkg=(lib+'/'+rel).split('/')[:-1]
        for n in ast.walk(t):
            if isinstance(n,ast.Import):
                for a in n.names:
                    if a.name.split('.')[0]==target:
                        if a.asname: al[a.asname]=a.name
                        else: al[target]=target
            elif isinstance(n,ast.ImportFrom):
                m=n.module or ''
                if n.level: 
                    base=pkg[:len(pkg)-n.level+1]; m='.'.join(base+([m] if m else []))
                if m.split('.')[0]==target:
                    for a in n.names: al[a.asname or a.name]=m+'.'+a.name
        seen=set()
        for n in ast.walk(t):
            if isinstance(n,(ast.Attribute,ast.Name)) and id(n) not in seen:
                m=n
                while isinstance(m,ast.Attribute): seen.add(id(m.value)); m=m.value
                d=dotted(n)
                if d and d[0] in al and isinstance(getattr(n,'ctx',None),ast.Load):
                    out['.'.join([al[d[0]]]+d[1:])][rel]+=1
    return out
if __name__=='__main__':
    r=scan(sys.argv[1],sys.argv[2])
    for k,v in sorted(r.items(),key=lambda x:(-sum(x[1].values()))): print(k,sum(v.values()),len(v),list(v)[:3])
