# Categories turned into columns: a table of 0 and 1 with a column for each category, full, sparse, or never made (the position of the 1 is kept instead).
# Two tables of the UCI repository: people and their income (some hundred categories), and stays in hospital (thousands). Run as categories.py <a folder with adult.data and
# diabetic_data.csv>. Writes categories.json. One thread.
import json, os, sys, time, warnings
os.environ["OPENBLAS_NUM_THREADS"] = "1"; os.environ["OMP_NUM_THREADS"] = "1"
import pandas as pd
from sklearn.ensemble import HistGradientBoostingClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import OneHotEncoder, OrdinalEncoder, StandardScaler, TargetEncoder
warnings.filterwarnings("ignore")
HERE = os.path.dirname(os.path.abspath(__file__))
out = {"about": "Categories as columns: full, sparse, or as positions; written by categories.py", "tables": []}
def fit(model, A, y, B, z):
    t = time.perf_counter(); model.fit(A, y); t = time.perf_counter() - t
    return {"seconds": round(t, 3), "auc": round(float(roc_auc_score(z, model.predict_proba(B)[:, 1])), 4)}
regression = lambda: LogisticRegression(C=1, max_iter=200)
income = pd.read_csv(os.path.join(sys.argv[1], "adult.data"), header=None, skipinitialspace=True)
stays = pd.read_csv(os.path.join(sys.argv[1], "diabetic_data.csv"), dtype=str, keep_default_na=False)
for name, X, y in [("income", income.iloc[:, [1, 3, 5, 6, 7, 8, 9, 13]], income[14] == ">50K"),       # the columns that are words
                   ("stays", stays.drop(columns=["encounter_id", "patient_nbr", "readmitted"]), stays["readmitted"] == "<30")]:      # is the patient back within a month?
    X = X.astype(str); X.columns = [str(c) for c in X.columns]; y = y.to_numpy()
    A, B, ya, yb = train_test_split(X, y, test_size=0.25, random_state=0, stratify=y)
    e = OneHotEncoder(handle_unknown="ignore"); S = e.fit_transform(A); T = e.transform(B)
    row = {"name": name, "rows": S.shape[0], "categories": X.shape[1], "columns": S.shape[1], "filled": S.nnz / (S.shape[0] * S.shape[1]),
           "sparse_bytes": S.data.nbytes + S.indices.nbytes + S.indptr.nbytes, "full_bytes": S.shape[0] * S.shape[1] * 8, "positions_bytes": S.shape[0] * X.shape[1] * 4}
    row["sparse"] = fit(regression(), S, ya, T, yb)
    if row["full_bytes"] < 6e9: row["full"] = fit(regression(), S.toarray(), ya, T.toarray(), yb)
    row["target_encoded"] = fit(make_pipeline(TargetEncoder(random_state=0), StandardScaler(), LogisticRegression()), A, ya, B, yb)
    trees = HistGradientBoostingClassifier(random_state=0)
    row["trees_on_codes"] = fit(make_pipeline(OrdinalEncoder(handle_unknown="use_encoded_value", unknown_value=-1), trees), A, ya, B, yb)
    out["tables"].append(row); print(row, flush=True)
json.dump(out, open(os.path.join(HERE, "categories.json"), "w"), indent=1)
