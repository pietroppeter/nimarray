# The fits of the post How an optimiser stops, shared by its scripts: the data (made from a seed, so that
# Nim makes the same bits), the loss and its gradient in NumPy, the lowest point, and two L-BFGS of our own.
#   uv run --with numpy==2.5.5 --with scipy==1.18.1 --with scikit-learn==1.10.0 python stop.py
import numpy as np

EPS = np.finfo(float).eps


def seeded(n, p, seed, classes=2, sizes=None, twin=False):
    """X uniform in [-1, 1), y drawn from a logistic model: only random_sample, so every bit is known."""
    r = np.random.RandomState(seed)
    X = r.random_sample((n, p)) * 2.0 - 1.0
    if twin:                                   # the second column is nearly the first
        X[:, 1] = X[:, 0] + 0.01 * X[:, 1]
    if classes == 2:
        w = r.random_sample(p) * 4.0 - 2.0
        z = np.zeros(n)
        for j in range(p):                     # a loop, so that no BLAS chooses the last bit
            z += X[:, j] * w[j]
        y = (r.random_sample(n) < 1.0 / (1.0 + np.exp(-z))).astype(float)
    else:
        W = r.random_sample((p, classes)) * 6.0 - 3.0
        z = X @ W - np.log(-np.log(r.random_sample((n, classes))))
        y = np.argmax(z, axis=1).astype(float)
    if sizes is not None:
        X = X * np.asarray(sizes, float)
    return X, y


def cases():
    from sklearn.datasets import load_breast_cancer, load_digits
    from sklearn.preprocessing import StandardScaler
    out = []
    X, y = seeded(200, 5, 1)
    out.append(("small", "200 rows, 5 columns", X, y, 1.0))
    out.append(("small, weak penalty", "the same, C = 10000", X, y, 1e4))
    X, y = seeded(200, 5, 1, sizes=[1.0, 10.0, 100.0, 1000.0, 10000.0])
    out.append(("small, unscaled", "the same, columns from 1 to 10000", X, y, 1.0))
    X, y = seeded(200, 5, 2, twin=True)
    out.append(("small, twin columns", "two columns nearly the same, C = 10000", X, y, 1e4))
    X, y = seeded(300, 4, 3, classes=3)
    out.append(("three classes", "300 rows, 4 columns, 3 classes", X, y, 1.0))
    X, y = seeded(5000, 50, 4)
    out.append(("larger", "5000 rows, 50 columns", X, y, 1.0))
    X, y = load_breast_cancer(return_X_y=True)
    out.append(("breast cancer, scaled", "569 rows, 30 columns", StandardScaler().fit_transform(X), y.astype(float), 1.0))
    out.append(("breast cancer, raw", "the same, as measured", X, y.astype(float), 1.0))
    X, y = load_digits(return_X_y=True)
    out.append(("digits", "1797 rows, 64 columns, 10 classes", X / 16.0, y.astype(float), 1.0))
    return out


def loss_gradient(X, y, C, dtype=float):
    """scikit-learn's loss: the mean over the rows, plus the penalty divided by C times the rows; the
    intercept is last and is not penalised. For K classes the coefficients are K after K, as scikit-learn's."""
    X = X.astype(dtype)
    n, p = X.shape
    K = int(y.max()) + 1
    l2 = dtype(1.0) / (dtype(C) * n)
    if K == 2:
        y = y.astype(dtype)
        def f(w):
            z = X @ w[:p] + w[p]
            loss = np.mean(np.logaddexp(dtype(0), z) - y * z) + l2 / 2 * (w[:p] @ w[:p])
            r = (1 / (1 + np.exp(-z)) - y) / n
            return loss, np.concatenate([X.T @ r + l2 * w[:p], [np.sum(r)]])
        size = p + 1
    else:
        Y = (y[:, None] == np.arange(K)).astype(dtype)
        def f(w):
            W = w.reshape((K, p + 1), order="F")
            Z = X @ W[:, :p].T + W[:, p]
            top = Z.max(axis=1, keepdims=True)
            lse = top[:, 0] + np.log(np.sum(np.exp(Z - top), axis=1))
            loss = np.mean(lse - np.sum(Y * Z, axis=1)) + l2 / 2 * np.sum(W[:, :p] ** 2)
            R = (np.exp(Z - lse[:, None]) - Y) / n
            G = np.empty_like(W)
            G[:, :p] = R.T @ X + l2 * W[:, :p]
            G[:, p] = np.sum(R, axis=0)
            return loss, G.ravel(order="F")
        size = K * (p + 1)
    return f, size


def hessian(X, y, C, w):
    n, p = X.shape
    K = int(y.max()) + 1
    A = np.hstack([X, np.ones((n, 1))])
    l2 = np.full(p + 1, 1.0 / (C * n)); l2[p] = 0.0
    if K == 2:
        q = 1 / (1 + np.exp(-(A @ w)))
        return A.T @ (A * (q * (1 - q) / n)[:, None]) + np.diag(l2)
    W = w.reshape((K, p + 1), order="F")
    Z = A @ W.T
    P = np.exp(Z - Z.max(axis=1, keepdims=True)); P /= P.sum(axis=1, keepdims=True)
    H = np.zeros((K, p + 1, K, p + 1))
    for a in range(K):
        for b in range(K):
            q = P[:, a] * ((a == b) - P[:, b]) / n
            H[a, :, b, :] = A.T @ (A * q[:, None])
        H[a, :, a, :] += np.diag(l2)
    order = np.arange(K * (p + 1)).reshape((K, p + 1), order="F")     # where each coefficient is in w
    out = np.empty((K * (p + 1),) * 2)
    out[np.ix_(order.ravel(), order.ravel())] = H.reshape(K * (p + 1), K * (p + 1))
    return out


def centred(w, y):
    """With K classes the same constant can be added to every intercept: scikit-learn makes their sum zero."""
    K = int(y.max()) + 1
    if K > 2:
        w = w.copy(); w[-K:] -= np.mean(w[-K:])
    return w


def lowest(X, y, C):
    """The lowest point: Newton's method, the gradient in 80-bit floats, until it stops moving."""
    f, size = loss_gradient(X, y, C, np.longdouble)
    w = np.zeros(size, np.longdouble)
    best = np.inf
    for _ in range(100):
        v, g = f(w)
        H = hessian(X, y, C, w.astype(float))
        d = 1 / np.sqrt(np.maximum(np.diag(H), 1e-300))            # columns of very different sizes
        step = d * (np.linalg.pinv(H * d[:, None] * d, rcond=1e-14, hermitian=True) @ (d * -g.astype(float)))
        t = 1.0
        while f(w + t * step)[0] > v and t > 1e-10: t /= 2
        size_now = float(np.max(np.abs(t * step)))
        if size_now >= best / 4 and size_now < 1e-12 * float(np.max(np.abs(w))): break
        w = w + t * step; best = size_now
    H = hessian(X, y, C, w.astype(float))
    d = 1 / np.sqrt(np.diag(H))
    inv = np.linalg.pinv(H * d[:, None] * d, rcond=1e-14, hermitian=True) * d[:, None] * d
    if int(y.max()) + 1 > 2:                                       # only directions that keep the intercepts' sum
        K = int(y.max()) + 1
        P = np.eye(size); P[-K:, -K:] -= 1.0 / K
        inv = P @ inv @ P
    reach = float(np.max(np.sum(np.abs(inv), axis=1)))             # how far a coefficient moves, for a slope of 1
    return centred(w, y), float(f(w)[0]), reach


def learn(X, y, C, tol=1e-4, max_iter=100):
    from sklearn.linear_model import LogisticRegression
    m = LogisticRegression(C=C, tol=tol, max_iter=max_iter).fit(X, y)
    w = np.concatenate([m.coef_, m.intercept_[:, None]], axis=1)
    return w.ravel(order="F"), int(m.n_iter_[0])


# ---- the textbook's L-BFGS, products of vectors only

def two_loops(g, S, Y):
    q = g.copy(); a = [0.0] * len(S)
    for i in range(len(S) - 1, -1, -1):
        a[i] = (S[i] @ q) / (S[i] @ Y[i]); q -= a[i] * Y[i]
    if S: q *= (S[-1] @ Y[-1]) / (Y[-1] @ Y[-1])
    for i in range(len(S)):
        q += (a[i] - (Y[i] @ q) / (S[i] @ Y[i])) * S[i]
    return -q


def halving(f, x, v, slope, d, t, most):
    """The simplest search: halve the step until the function went down enough."""
    for k in range(most):
        xn = x + t * d; vn, gn = f(xn)
        if vn <= v + 1e-4 * t * slope: return t, xn, vn, gn, k + 1
        t /= 2
    return None


def more_thuente(f, x, v, slope, d, t, most):
    """SciPy's search, from its own Python translation of MINPACK-2, with L-BFGS-B's constants."""
    from scipy.optimize._dcsrch import DCSRCH
    last = {}; count = 0
    s = DCSRCH(lambda: 0, lambda: 0, 1e-3, 0.9, 0.1, 0.0, 1e10)
    t, _, _, task = s._iterate(t, v, slope, b"START")
    for k in range(most):
        if task[:2] != b"FG": break
        xn = x + d if t == 1.0 else t * d + x
        vn, gn = f(xn); count += 1; last = (t, xn, vn, gn)
        t, _, _, task = s._iterate(t, vn, float(gn @ d), task)
    if not last or task[:2] == b"FG": return None
    return (*last, count)


def lbfgs(f, x, search=more_thuente, m=10, gtol=1e-4, ftol=64 * EPS, maxiter=100000, maxls=50, path=None):
    v, g = f(x); S, Y = [], []; k = 0; calls = 1; why = "slope"
    while np.max(np.abs(g)) > gtol:
        d = two_loops(g, S, Y); slope = float(g @ d)
        t = 1.0 if k else 1.0 / np.linalg.norm(d)             # the first step is one long, as SciPy's
        r = search(f, x, v, slope, d, t, maxls) if slope < 0 else None
        if r is None:
            if not S: why = "stuck"; break
            S, Y = [], []; continue
        t, xn, vn, gn, c = r; calls += c; k += 1
        s, dy = xn - x, gn - g
        if (gn @ d - slope) * t > EPS * -slope * t:
            S.append(t * d); Y.append(dy)
            if len(S) > m: S.pop(0); Y.pop(0)
        old, x, v, g = v, xn, vn, gn
        if path is not None: path.append(x.copy())
        if np.max(np.abs(g)) <= gtol: break
        if old - v <= ftol * max(abs(old), abs(v), 1.0): why = "loss"; break
        if k >= maxiter: why = "steps"; break
    return x, v, g, k, calls, why
