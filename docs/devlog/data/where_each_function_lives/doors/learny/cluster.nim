## A sketch of our scikit-learn's clusters, which stands on the other two.
import narry
import ../algy/distance

type
  KMeans* = object
    nClusters*: int
  FittedKMeans* = object
    clusterCenters*, labels*: Array

proc kMeans*(nClusters: int): KMeans = KMeans(nClusters: nClusters)

proc fit*(s: KMeans; X: Array): FittedKMeans {.raises: ArrayError.} =
  ## Ten rounds from the first rows. The real one chooses its start with care.
  result = FittedKMeans(clusterCenters: X, labels: X)
  var centers = astype(X[0 ..< s.nClusters], dtFloat64)
  for round in 1 .. 10:
    result.labels = argmin(cdist(X, centers), axis = 1)
    var rows: seq[Array] = @[]
    for k in 0 ..< s.nClusters: rows.add mean(X[result.labels == k], axis = 0)
    centers = stack(rows, axis = 0)
  result.clusterCenters = centers
