## What moving ten million float32 between the processor and the GPU is made of: `sh tools/gpu.sh c -d:danger -r docs/devlog/data/an_array_in_a_gpu/copies.nim`
import narry, std/[monotimes,times]
from narry/backends/gpu import gpuWait
template t(name:string, code:untyped) =
  var b=1e9
  for r in 0..4:
    let s=getMonoTime(); code; b=min(b,float((getMonoTime()-s).inMicroseconds)/1000)
  echo name," | ",b,""
let x=ones([10_000_000],dtFloat32,bkCpu)
let g=x.to(bkGpu)
t "to gpu": (let a=x.to(bkGpu); gpuWait())
t "to cpu": (let a=g.to(bkCpu))
t "values of cpu": (let a=values(x))
let v=values(x)
t "asarray cpu": (let a=asarray(v,bkCpu))
t "asarray gpu": (let a=asarray(v,bkGpu); gpuWait())
t "values of gpu": (let a=values(g))
