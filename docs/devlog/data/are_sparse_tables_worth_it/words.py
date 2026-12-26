# The words of 11,314 newsgroup messages as a table, a column for each word: how much memory it takes full and sparse, how long a logistic
# regression takes on both when only the commonest words are kept, and how many of 7,532 other messages it gets right. Writes words.json. One thread.
import json, os, time, warnings
os.environ["OPENBLAS_NUM_THREADS"] = "1"; os.environ["OMP_NUM_THREADS"] = "1"
import numpy as np
from sklearn.datasets import fetch_20newsgroups
from sklearn.decomposition import TruncatedSVD
from sklearn.feature_extraction.text import HashingVectorizer, TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.naive_bayes import MultinomialNB
warnings.filterwarnings("ignore")
HERE = os.path.dirname(os.path.abspath(__file__))
# without headers, footers and quotes, which give the group away
train = fetch_20newsgroups(subset="train", remove=("headers", "footers", "quotes"))
test = fetch_20newsgroups(subset="test", remove=("headers", "footers", "quotes"))
def size(X): return X.data.nbytes + X.indices.nbytes + X.indptr.nbytes
def fit(model, X, Z):
    t = time.perf_counter(); model.fit(X, train.target); t = time.perf_counter() - t
    return round(t, 3), round(float(model.score(Z, test.target)), 4)
regression = lambda: LogisticRegression(C=10, max_iter=100)
rows = []
for words in [250, 1000, 4000, 16000, None]:
    v = TfidfVectorizer(max_features=words, sublinear_tf=True)
    X = v.fit_transform(train.data); Z = v.transform(test.data)
    row = {"words": X.shape[1], "nonzero": int(X.nnz), "filled": X.nnz / (X.shape[0] * X.shape[1]), "sparse_bytes": size(X), "full_bytes": X.shape[0] * X.shape[1] * 8}
    row["sparse_s"], row["right"] = fit(regression(), X, Z)
    row["bayes_sparse_s"], row["bayes_right"] = fit(MultinomialNB(alpha=0.1), X, Z)
    if row["full_bytes"] < 4e9:
        F, G = X.toarray(), Z.toarray()
        row["full_s"], again = fit(regression(), F, G)
        assert abs(again - row["right"]) < 0.005, (again, row["right"])
    rows.append(row); print(row, flush=True)
others = []
v = TfidfVectorizer(sublinear_tf=True); X = v.fit_transform(train.data); Z = v.transform(test.data)
for k in [100, 300]:
    t = time.perf_counter(); s = TruncatedSVD(k, random_state=0); F = s.fit_transform(X); t = time.perf_counter() - t
    a, right = fit(regression(), F, s.transform(Z)); others.append({"way": "svd", "columns": k, "prepare_s": round(t, 3), "fit_s": a, "right": right}); print(others[-1], flush=True)
for k in [1024, 4096]:
    h = HashingVectorizer(n_features=k); F = h.transform(train.data).toarray()
    a, right = fit(regression(), F, h.transform(test.data).toarray()); others.append({"way": "hashing", "columns": k, "fit_s": a, "right": right}); print(others[-1], flush=True)
json.dump({"about": "A logistic regression on the words of newsgroup messages, full and sparse; written by words.py", "rows_of_table": X.shape[0], "tested_on": Z.shape[0], "by_words": rows, "squeezed": others}, open(os.path.join(HERE, "words.json"), "w"), indent=1)
