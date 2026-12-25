# scikit-learn's own check of an estimator on another library's arrays (check_array_api_input, with the
# values compared with NumPy's), for the estimators its own tests list. Writes estimators.json in the folder given.
import json, os, re, sys, warnings
from collections import namedtuple
os.environ["SCIPY_ARRAY_API"] = "1"
warnings.simplefilter("ignore")
from sklearn.covariance import OAS, LedoitWolf
from sklearn.decomposition import PCA
from sklearn.discriminant_analysis import LinearDiscriminantAnalysis
from sklearn.kernel_approximation import Nystroem
from sklearn.linear_model import (LogisticRegression, LogisticRegressionCV, PoissonRegressor, Ridge, RidgeClassifier,
                                  RidgeClassifierCV, RidgeCV)
from sklearn.mixture import GaussianMixture
from sklearn.naive_bayes import GaussianNB
from sklearn.preprocessing import (Binarizer, KernelCenterer, MaxAbsScaler, MinMaxScaler, Normalizer,
                                   PolynomialFeatures, StandardScaler)
from sklearn.utils.estimator_checks import check_array_api_input

Place = namedtuple("Place", "xp device")
ESTIMATORS = [
    LogisticRegression(solver="lbfgs"), LogisticRegression(solver="newton-cg"),
    LogisticRegressionCV(solver="lbfgs", cv=2), PoissonRegressor(solver="lbfgs"), PoissonRegressor(solver="newton-cg"),
    GaussianNB(), StandardScaler(), MinMaxScaler(), MaxAbsScaler(), Normalizer(), Binarizer(), PolynomialFeatures(),
    KernelCenterer(), Ridge(solver="cholesky"), Ridge(solver="svd"), RidgeCV(), RidgeClassifier(solver="cholesky"),
    RidgeClassifierCV(), PCA(n_components=2, svd_solver="full"), PCA(n_components=2, svd_solver="covariance_eigh"),
    PCA(n_components=2, svd_solver="randomized", power_iteration_normalizer="QR", random_state=0),
    Nystroem(n_components=5), LinearDiscriminantAnalysis(solver="svd"), LedoitWolf(), OAS(),
    GaussianMixture(n_components=2, init_params="random", random_state=0)]
rows = []
for estimator in ESTIMATORS:
    row = {"estimator": re.sub(r"\s+", " ", str(estimator)), "asks": ""}
    try:
        check_array_api_input(type(estimator).__name__, estimator, Place("nimarray", None), check_values=True)
    except AttributeError as error:
        row["asks"] = re.search(r"no attribute '(\w+)'", str(error)).group(1)
    rows.append(row)
json.dump(rows, open(os.path.join(sys.argv[1], "estimators.json"), "w"))
