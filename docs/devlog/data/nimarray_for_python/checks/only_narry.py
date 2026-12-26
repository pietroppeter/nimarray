# A pytest plugin: scikit-learn's array API tests, which run once for each library installed, run on
# narry alone. BORROW=1 lends it NumPy's linear algebra, to see what is left when that is not missing.
import os

import narry as xp
import numpy as np
import sklearn.utils._array_api as array_api


def only_narry(include_numpy_namespaces=True):
    yield "narry"


array_api.yield_namespaces = only_narry

BORROWED = """cholesky cross det diagonal eigh eigvalsh inv matrix_norm matrix_power matrix_rank outer pinv
qr slogdet solve svd svdvals trace vector_norm""".split()


def lent(name):
    def through_numpy(*args, **options):
        answer = getattr(np.linalg, name)(*[np.asarray(a) if isinstance(a, xp.Array) else a for a in args], **options)
        back = lambda a: xp.asarray(np.ascontiguousarray(a) if np.ndim(a) else np.asarray(a))
        return type(answer)(*map(back, answer)) if hasattr(answer, "_fields") else back(answer)
    return staticmethod(through_numpy)


if os.environ.get("BORROW"):
    for name in BORROWED:
        setattr(xp.linalg, name, lent(name))
