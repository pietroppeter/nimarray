# The rest of the linalg extension, for the package of the post *nimarray for Python*: again.sh adds these lines to its __init__.py.


def _named_answers(*names):
    return lambda name, *xs, **p: _Answers(names, _call(name, *xs, **p))


def _order(ord):
    # JSON has no infinity: its name goes through the door
    return str(ord) if ord in (math.inf, -math.inf) else ord


class linalg(linalg):
    cholesky = staticmethod(lambda x, /, *, upper=False: _one("cholesky", x, upper=upper))
    cross = staticmethod(lambda x1, x2, /, *, axis=-1: _one("cross", x1, x2, axis=axis))
    det = staticmethod(lambda x, /: _one("det", x))
    diagonal = staticmethod(lambda x, /, *, offset=0: _one("diagonal", x, offset=offset))
    eig = staticmethod(lambda x, /: _named_answers("eigenvalues", "eigenvectors")("eig", x))
    eigh = staticmethod(lambda x, /: _named_answers("eigenvalues", "eigenvectors")("eigh", x))
    eigvals = staticmethod(lambda x, /: _one("eigvals", x))
    eigvalsh = staticmethod(lambda x, /: _one("eigvalsh", x))
    inv = staticmethod(lambda x, /: _one("inv", x))
    matrix_norm = staticmethod(lambda x, /, *, keepdims=False, ord="fro": _one("matrix_norm", x, keepdims=keepdims, ord=_order(ord)))
    matrix_power = staticmethod(lambda x, n, /: _one("matrix_power", x, n=n))
    matrix_rank = staticmethod(lambda x, /, *, rtol=None: _one("matrix_rank", x, rtol=rtol))
    outer = staticmethod(lambda x1, x2, /: _one("outer", x1, x2))
    pinv = staticmethod(lambda x, /, *, rtol=None: _one("pinv", x, rtol=rtol))
    qr = staticmethod(lambda x, /, *, mode="reduced": _named_answers("Q", "R")("qr", x, mode=mode))
    slogdet = staticmethod(lambda x, /: _named_answers("sign", "logabsdet")("slogdet", x))
    solve = staticmethod(lambda x1, x2, /: _one("solve", x1, x2))
    svd = staticmethod(lambda x, /, *, full_matrices=True: _named_answers("U", "S", "Vh")("svd", x, full_matrices=full_matrices))
    svdvals = staticmethod(lambda x, /: _one("svdvals", x))
    trace = staticmethod(lambda x, /, *, offset=0, dtype=None: _one("trace", x if dtype is None else astype(x, dtype), offset=offset))
    vector_norm = staticmethod(lambda x, /, *, axis=None, keepdims=False, ord=2: _one("vector_norm", x, axis=axis, keepdims=keepdims, ord=_order(ord)))


class LinAlgError(ValueError):
    """What scikit-learn waits for when a table has no inverse, to go another way."""


def _tells_no_inverse(f):
    def told(*xs, **p):
        try:
            return f(*xs, **p)
        except ValueError as error:                 # nimarray has one kind of error: only its words say which
            if "has no inverse" in str(error) or "is not positive" in str(error):
                raise LinAlgError(str(error)) from None
            raise
    return staticmethod(told)


if not os.environ.get("ONE_KIND_OF_ERROR"):
    linalg.LinAlgError = LinAlgError
    for _asked in ("cholesky", "inv", "solve"):
        setattr(linalg, _asked, _tells_no_inverse(getattr(linalg, _asked)))
