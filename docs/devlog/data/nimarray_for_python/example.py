# scikit-learn fits a logistic regression on nimarray's arrays. Run with SCIPY_ARRAY_API=1.
import nimarray as xp
import sklearn
from sklearn.datasets import load_breast_cancer
from sklearn.linear_model import LogisticRegression
from sklearn.preprocessing import StandardScaler

sklearn.set_config(array_api_dispatch=True)
X, y = load_breast_cancer(return_X_y=True)       # NumPy's: 569 patients, 30 measures of each
X, y = xp.asarray(X), xp.asarray(y)              # nimarray's from here on

X = StandardScaler().fit_transform(X)
model = LogisticRegression().fit(X, y)
print(type(model.coef_), model.coef_.shape)
print("steps", int(model.n_iter_[0]), "score", round(model.score(X, y), 4))
