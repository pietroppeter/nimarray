"""NumPy's product of the same shapes in float32, with every core it takes, and Apple's MLX where it installs."""
import time, numpy as np
S = [(64,64,64),(256,256,256),(512,512,512),(1024,1024,1024),(2048,2048,2048),(100000,32,1),(100000,32,8),(100000,32,32),(32,100000,1),(32,100000,8),(32,100000,32),(4096,256,256),(256,100000,8)]
print("numpy", np.__version__); np.show_config()
r = np.random.default_rng(1)
def best(f, turns=15):
    b = 1e9
    for _ in range(turns):
        t = time.perf_counter(); f(); b = min(b, time.perf_counter() - t)
    return b * 1e3
for m, k, n in S:
    a, b = r.random((m, k), np.float32), r.random((k, n), np.float32)
    print(f"{m:6} x {k:6} x {n:4}  numpy {best(lambda: a @ b):9.2f} ms", flush=True)
try:
    import mlx.core as mx
    for m, k, n in S:
        a, b = mx.array(r.random((m, k), np.float32)), mx.array(r.random((k, n), np.float32)); mx.eval(a, b)
        print(f"{m:6} x {k:6} x {n:4}  mlx   {best(lambda: mx.eval(a @ b)):9.2f} ms", flush=True)
except Exception as e: print("no mlx:", e)
