# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""What NumPy does with a plain number beside an array, with an in-place operator and with a
write through brackets: asked before the operators were written, so that they follow it.

    uv run docs/devlog/data/operators_and_brackets/beside.py > beside.txt

The first table is NumPy's rule for what an in-place answer may be written back as
(`same_kind`): a row is the dtype of the answer, a column the dtype of the array.
"""
import warnings

import numpy as np

warnings.simplefilter("ignore")

D=["bool","int8","int16","int32","int64","uint8","uint16","uint32","uint64","float32","float64"]
print("same_kind rows from->to")
for a in D:
    print(a.ljust(8), "".join("1" if np.can_cast(a,b,"same_kind") else "0" for b in D))
def t(f):
    try: r=f(); return f"{r.dtype} {r.tolist()}"
    except Exception as e: return type(e).__name__+": "+str(e)[:80]
i8=np.array([1,2,3],dtype="int8"); u8=np.array([1,2,3],dtype="uint8"); b=np.array([True,False]); f4=np.array([1.5,2],dtype="float32"); u64=np.array([1,2],dtype="uint64")
for name,f in {
 "i8+1":lambda:i8+1,"i8+300":lambda:i8+300,"i8+1.5":lambda:i8+1.5,"1.5+i8":lambda:1.5+i8,"b+1":lambda:b+1,"b+1.5":lambda:b+1.5,"b+True":lambda:b+True,"i8+True":lambda:i8+True,
 "f4+1":lambda:f4+1,"f4+1e300":lambda:f4+1e300,"f4*2.5":lambda:f4*2.5,"u8<300":lambda:u8<300,"u8==-1":lambda:u8==-1,"u64+(-1)":lambda:u64+(-1),"u64<-1":lambda:u64<-1,"i8<1.5":lambda:i8<1.5,
 "b==True":lambda:b==True,"b<1":lambda:b<1,"i8/2":lambda:i8/2,"i8//2":lambda:i8//2,"i8%2":lambda:i8%2,"f4//2":lambda:f4//2, "2-i8":lambda:2-i8,"b&b":lambda:b&b,"~b":lambda:~b,"-b":lambda:-b,
}.items(): print(name.ljust(10), t(f))
def ip(a,op,v):
    a=a.copy()
    try:
        if op=="+": a+=v
        elif op=="*": a*=v
        elif op=="/": a/=v
        elif op=="-": a-=v
        return f"{a.dtype} {a.tolist()}"
    except Exception as e: return type(e).__name__+": "+str(e)[:90]
print("i8+=1.5", ip(i8,"+",1.5)); print("i8+=f4arr", ip(i8,"+",f4[:1])); print("i8/=2", ip(i8,"/",2)); print("f4+=f8", ip(f4,"+",np.array([1e-9,1.0]))); print("i8+=i64", ip(i8,"+",np.array([200,1,1])))
print("u8+=i8", ip(u8,"+",i8)); print("i8+=u8", ip(i8,"+",u8)); print("b+=b",ip(b,"+",b)); print("b+=1",ip(b,"+",1)); print("i8+=300",ip(i8,"+",300)); print("i8 += 2x3", ip(i8,"+",np.ones((2,3),dtype="int8")))
print("u8-=1", ip(u8,"-",1)); print("f4*=2", ip(f4,"*",2)); print("u8+=u64",ip(u8,"+",u64[:1])); print("u8+=i64",ip(u8,"+",np.array([1],dtype="int64")))
x=np.arange(6,dtype="int8"); 
try:
    x[1:3]=np.array([1.7,2.9]); print("setitem float into int8", x.tolist())
except Exception as e: print(e)
x[0]=2.9; print(x.tolist())
try: x[0]=300
except Exception as e: print("x[0]=300", type(e).__name__, e)
