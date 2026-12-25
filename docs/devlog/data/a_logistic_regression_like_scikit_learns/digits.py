# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1", "scikit-learn==1.10.0"]
# ///
"""The handwritten digits that come with scikit-learn, and what scikit-learn learns from them.

    uv run docs/devlog/data/a_logistic_regression_like_scikit_learns/digits.py

Writes digits.txt, a line for each picture: its digit, a space, and 64 pixels from 0 to 16, one letter each (0 to 9, a to g).
Writes answers.json: a regression fitted on the first 1200 pictures, asked about the other 597, and
what scikit-learn says of a row very far from its points.
"""
import json
import os
import subprocess
import sys
import warnings
from pathlib import Path

# the same instructions on every processor, as in tools/fits.py
SAME = {"OPENBLAS_CORETYPE": "Haswell", "OPENBLAS_NUM_THREADS": "1", "OMP_NUM_THREADS": "1",
        "NPY_DISABLE_CPU_FEATURES": "X86_V4 AVX512_ICL AVX512_SPR"}
if any(os.environ.get(k) != v for k, v in SAME.items()):
    sys.exit(subprocess.run([sys.executable, *sys.argv], env=os.environ | SAME).returncode)

import numpy as np
import sklearn
from sklearn.datasets import load_digits
from sklearn.linear_model import LogisticRegression

here = Path(__file__).parent
digits = load_digits()
pixels, y = digits.data.astype(int), digits.target
lines = [f"{c} " + "".join("0123456789abcdefg"[v] for v in row) for c, row in zip(y, pixels)]
(here / "digits.txt").write_text("\n".join(lines) + "\n")

X, seen = pixels / 16, 1200
model = LogisticRegression().fit(X[:seen], y[:seen])
close = LogisticRegression(tol=1e-8, max_iter=2000).fit(X[:seen], y[:seen])
six = LogisticRegression().fit(np.array([[-2.0], [-1], [0.5], [-0.5], [1], [2]]), [0, 0, 0, 1, 1, 1])
far = []
with warnings.catch_warnings():
    warnings.simplefilter("ignore")      # it takes the logarithm of 0
    for x in [2.0, 30.0, 45.0, 60.0, 1000.0]:
        far.append({"x": x, "score": six.decision_function([[x]])[0], "p": six.predict_proba([[x]])[0].tolist(),
                    "log": [str(v) for v in six.predict_log_proba([[x]])[0]]})
out = {"scikit-learn": sklearn.__version__, "steps": int(model.n_iter_[0]), "coef": model.coef_.tolist(), "intercept": model.intercept_.tolist(),
       "closeSteps": int(close.n_iter_[0]), "closeCoef": close.coef_.tolist(), "closeIntercept": close.intercept_.tolist(),
       "predictions": model.predict(X[seen:]).tolist(), "score": model.score(X[seen:], y[seen:]), "seenScore": model.score(X[:seen], y[:seen]), "far": far}
(here / "answers.json").write_text(json.dumps(out) + "\n")
print(out["steps"], out["closeSteps"], out["score"], out["seenScore"], far)
