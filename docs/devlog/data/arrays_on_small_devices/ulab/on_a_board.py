# ulab on an emulated microcontroller (Arm's MPS2 board with a Cortex-M3, in QEMU): the calculation
# of the post, what an array costs in memory, and what happens when a uint8 is too small.
# on_a_board.txt is what it printed.
import gc
from ulab import numpy as np

a = np.array([[0, 1, 2, 3], [4, 5, 6, 7], [8, 9, 10, 11]], dtype=np.float)
m = np.mean(a, axis=1).reshape((3, 1))
print("sum of what is left:", np.sum(a - m, axis=0))

def used():
    return gc.mem_alloc()

gc.collect()
t0 = used(); z = np.zeros((10, 100), dtype=np.uint8)
t1 = used(); v = z[::2]
t2 = used(); f = np.zeros((10, 100))
t3 = used()
print("1000 uint8:", t1 - t0, "bytes")
print("a view of half of them:", t2 - t1, "bytes")
print("1000 float:", t3 - t2, "bytes")
print("memory for Python in all:", gc.mem_alloc() + gc.mem_free(), "bytes")
print("200 + 100 in uint8:", np.array([200], dtype=np.uint8) + np.array([100], dtype=np.uint8))
