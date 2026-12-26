#!/bin/sh
# sh build.sh NARRY WGPU: builds `try` in this folder from narry's through_wgpu.c, which here also asks for the GPU's own small
# products when it has them, and can compile a kernel with no checks inside it.
set -e
cd "$(dirname "$0")"
python3 - "$1/src/narry/backends/gpu/through_wgpu.c" <<'P'
import sys
s = open(sys.argv[1]).read()
def change(a, b):
    global s
    assert s.count(a) == 1, a
    s = s.replace(a, b)
change("static WGPUBuffer newBuffer(", "static int unchecked = 0, cooperative = 0;\nstatic WGPUBuffer newBuffer(")
change("  wish.requiredLimits = &limits;\n", """  wish.requiredLimits = &limits;
  static WGPUFeatureName extra[1] = {(WGPUFeatureName)WGPUNativeFeature_CooperativeMatrix};
  cooperative = getenv("COOP") != NULL && wgpuAdapterHasFeature(adapter, extra[0]);
  if (cooperative) { wish.requiredFeatures = extra; wish.requiredFeatureCount = 1; }
""")
change("wgpuDeviceCreateShaderModule(device, &wish);", "unchecked ? wgpuDeviceCreateShaderModuleTrusted(device, &wish, WGPUShaderRuntimeChecks_None) : wgpuDeviceCreateShaderModule(device, &wish);")
open("way.c", "w").write(s)
P
if [ "$(uname -s)" = Darwin ]; then
  more="-framework Metal -framework QuartzCore -framework Foundation -framework CoreFoundation -framework CoreGraphics -framework IOKit -lobjc"
else more="-ldl -lpthread"; fi
cc -O2 -w -I"$2/include/webgpu" -o try try.c "$2/lib/libwgpu_native.a" -lm $more
