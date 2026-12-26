# NumPy's eigenvalues of the table of the polynomial with the roots 1 to 20: uv run --with numpy==2.5.5 python numpy_roots.py > numpy.txt
import numpy as np
c = [1]
for r in range(1,21):
    c = [a-r*b for a,b in zip(c+[0],[0]+c)]
n = 20
A = np.zeros((n, n))
A[0] = [-float(x) for x in c[1:]]
A[range(1, n), range(n - 1)] = 1
for x in np.sort(np.linalg.eigvals(A).real): print(f"{x:.2f}")
