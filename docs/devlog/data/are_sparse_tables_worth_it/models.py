# Every model of scikit-learn that says it accepts a sparse table, taught the same table twice: full and sparse. The table is words in newsgroup messages, 1,500 messages
# by the 4,000 commonest words. Says which was faster and whether they learnt the same. Writes models.json. One thread, the fastest of up to three rounds, 25 seconds at most for each. A model that
# models.json has already is not asked again: delete the file to ask all.
import json, multiprocessing, os, time, warnings
os.environ["OPENBLAS_NUM_THREADS"] = "1"; os.environ["OMP_NUM_THREADS"] = "1"
import numpy as np
from scipy.sparse import issparse
from sklearn.base import clone
from sklearn.datasets import fetch_20newsgroups
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.utils import get_tags
from sklearn.utils.discovery import all_estimators
warnings.filterwarnings("ignore")
HERE = os.path.dirname(os.path.abspath(__file__))
d = fetch_20newsgroups(subset="train", remove=("headers", "footers", "quotes"), categories=["sci.med", "sci.space", "rec.autos", "sci.crypt"])
S = TfidfVectorizer(max_features=4000).fit_transform(d.data[:1500]); F = S.toarray(); y = d.target[:1500]
def full(a): return a.toarray() if issparse(a) else np.asarray(a)
def answer(m, X):
    for name in ["decision_function", "predict_proba", "predict", "transform"]:
        if hasattr(m, name): return full(getattr(m, name)(X[:200])).astype(float)
    return np.asarray(getattr(m, "labels_", 0), float)
def teach(model, X):
    best = None; begun = time.perf_counter()
    for _ in range(3):
        m = clone(model); t = time.perf_counter(); m.fit(X, y); t = time.perf_counter() - t
        best = t if best is None else min(best, t)
        if time.perf_counter() - begun > 3: break
    return best, answer(m, X)
def ask(pipe, model, X):
    try: pipe.send(teach(model, X))
    except Exception as e: pipe.send(str(e).split("\n")[0][:120])
def limited(model, X, seconds=25):
    """In a process of its own: a compiled loop does not listen when it is told to stop."""
    here, there = multiprocessing.Pipe(); p = multiprocessing.get_context("fork").Process(target=ask, args=(there, model, X)); p.start()
    said = here.recv() if here.poll(seconds) else "over 25 seconds"
    p.kill(); p.join(); return said
TO = os.path.join(HERE, "models.json")
out = json.load(open(TO))["models"] if os.path.exists(TO) else []
known = {r["model"] for r in out}
for name, cls in all_estimators():
    if name in known: continue
    try: model = cls(); takes = get_tags(model).input_tags.sparse
    except Exception: continue          # it needs another model to be made
    if not takes: continue
    if "random_state" in model.get_params(): model.set_params(random_state=0)
    row = {"model": name, "part": cls.__module__.split(".")[1]}; got = {}
    for kind, X in [("sparse", S), ("full", F)]:
        said = limited(model, X)
        if isinstance(said, str): row[kind + "_stopped"] = said
        else: row[kind] = round(said[0], 5); got[kind] = said[1]
    if len(got) == 2:
        a, b = got["sparse"], got["full"]
        row["same"] = bool(a.shape == b.shape and np.allclose(a, b, rtol=1e-3, atol=1e-3))
    out.append(row); print(row, flush=True)
json.dump({"about": "Every model that accepts a sparse table, taught the same words full and sparse; written by models.py", "rows": S.shape[0], "columns": S.shape[1],
           "filled": S.nnz / (S.shape[0] * S.shape[1]), "models": out}, open(TO, "w"), indent=1)
