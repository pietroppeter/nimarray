# Writes the tables of words.py and categories.py as plain numbers that fit.nim reads, with scikit-learn's answers to the same questions. Run as export.py <a folder that has
# diabetic_data.csv>; the numbers go there, and the answers in fit_python.json. One thread.
import json, os, sys, time, warnings
os.environ["OPENBLAS_NUM_THREADS"] = "1"; os.environ["OMP_NUM_THREADS"] = "1"
import numpy as np, pandas as pd
from sklearn.datasets import fetch_20newsgroups
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.preprocessing import OneHotEncoder
warnings.filterwarnings("ignore")
HERE = os.path.dirname(os.path.abspath(__file__)); TO = sys.argv[1]
out = {"about": "scikit-learn's answers to what fit.nim asks; written by export.py"}
def put(name, a, kind): np.asarray(a).astype(kind).tofile(os.path.join(TO, name))
def write(name, S, y):
    S = S.tocsr(); S.sort_indices(); best = 1e9
    for _ in range(3):
        m = LogisticRegression(C=1.0, max_iter=100); t = time.perf_counter(); m.fit(S, y); best = min(best, time.perf_counter() - t)
        if best > 5: break
    put(name + ".size", [S.shape[0], S.shape[1], S.nnz], "<i8"); put(name + ".starts", S.indptr, "<i4"); put(name + ".places", S.indices, "<i4"); put(name + ".numbers", S.data, "<f8"); put(name + ".y", y, "<i8")
    out[name] = {"rows": S.shape[0], "columns": S.shape[1], "nonzero": int(S.nnz), "seconds": round(best, 3), "steps": int(m.n_iter_[0]), "coef_sum_of_squares": float((m.coef_ ** 2).sum()), "right": float(m.score(S, y))}
    print(name, out[name], flush=True)
d = fetch_20newsgroups(subset="train", remove=("headers", "footers", "quotes"))
write("words4000", TfidfVectorizer(max_features=4000, sublinear_tf=True).fit_transform(d.data), d.target)
write("words", TfidfVectorizer(sublinear_tf=True).fit_transform(d.data), d.target)
s = pd.read_csv(os.path.join(TO, "diabetic_data.csv"), dtype=str, keep_default_na=False)
write("stays", OneHotEncoder().fit_transform(s.drop(columns=["encounter_id", "patient_nbr", "readmitted"])), (s["readmitted"] == "<30").to_numpy().astype(int))
json.dump(out, open(os.path.join(HERE, "fit_python.json"), "w"), indent=1)
