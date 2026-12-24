## NumPy's values for the formulas of the post. Written by formulas.py: do not edit.
type
  Numbers* = object
    whole*: bool
    shape*: seq[int]
    f*: seq[float]
    i*: seq[int]
  Case* = object
    name*: string
    arguments*: seq[Numbers]
    answer*: Numbers

proc cases*(): seq[Case] =
  ## Every formula with its arguments and NumPy's answer.
  result = @[]
  result.add Case(name: "floor-small", arguments: @[
    Numbers(whole: false, shape: @[4, 3], f: @[1.764, 0.4, 0.979, 2.241, 1.868, 0.977, 0.95, 0.151, 0.103, 0.411, 0.144, 1.454], i: newSeq[int](0)),
    Numbers(whole: false, shape: newSeq[int](0), f: @[0.5], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[4, 3], f: @[1.764, 0.0, 0.979, 2.241, 1.868, 0.977, 0.95, 0.0, 0.0, 0.0, 0.0, 1.454], i: newSeq[int](0)))
  result.add Case(name: "floor-small-recorded", arguments: @[
    Numbers(whole: false, shape: @[4, 3], f: @[1.764, 0.4, 0.979, 2.241, 1.868, 0.977, 0.95, 0.151, 0.103, 0.411, 0.144, 1.454], i: newSeq[int](0)),
    Numbers(whole: false, shape: newSeq[int](0), f: @[0.5], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[4, 3], f: @[1.764, 0.0, 0.979, 2.241, 1.868, 0.977, 0.95, 0.0, 0.0, 0.0, 0.0, 1.454], i: newSeq[int](0)))
  result.add Case(name: "step-gains", arguments: @[
    Numbers(whole: false, shape: @[5], f: @[1.0, 1.0, 1.0, 1.0, 1.0], i: newSeq[int](0)),
    Numbers(whole: false, shape: @[5], f: @[1.5, -0.5, 0.0, -2.0, 0.25], i: newSeq[int](0)),
    Numbers(whole: false, shape: @[5], f: @[0.25, -2.0, 0.0, -0.5, 1.5], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[5], f: @[0.8, 0.8, 0.8, 0.8, 0.8], i: newSeq[int](0)))
  result.add Case(name: "two-branches", arguments: @[
    Numbers(whole: false, shape: @[5], f: @[1.5, -0.5, 0.0, -2.0, 0.25], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[5], f: @[3.4816890703380645, -0.6487212707001282, 0.0, -6.38905609893065, 0.2840254166877414], i: newSeq[int](0)))
  result.add Case(name: "two-branches-recorded", arguments: @[
    Numbers(whole: false, shape: @[5], f: @[1.5, -0.5, 0.0, -2.0, 0.25], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[5], f: @[3.4816890703380645, -0.6487212707001282, 0.0, -6.38905609893065, 0.2840254166877414], i: newSeq[int](0)))
  result.add Case(name: "mean-of-finite", arguments: @[
    Numbers(whole: false, shape: @[5], f: @[1.0, NaN, 3.0, Inf, 5.5], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: newSeq[int](0), f: @[3.1666666666666665], i: newSeq[int](0)))
  result.add Case(name: "mean-of-finite-recorded", arguments: @[
    Numbers(whole: false, shape: @[5], f: @[1.0, NaN, 3.0, Inf, 5.5], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: newSeq[int](0), f: @[3.1666666666666665], i: newSeq[int](0)))
  result.add Case(name: "class-mean", arguments: @[
    Numbers(whole: false, shape: @[4, 3], f: @[1.764, 0.4, 0.979, 2.241, 1.868, -0.977, 0.95, -0.151, -0.103, 0.411, 0.144, 1.454], i: newSeq[int](0)),
    Numbers(whole: true, shape: @[4], f: newSeq[float](0), i: @[0, 1, 2, 1])],
    answer: Numbers(whole: false, shape: @[3], f: @[1.326, 1.006, 0.2385], i: newSeq[int](0)))
  result.add Case(name: "bins-in-use", arguments: @[
    Numbers(whole: false, shape: @[4], f: @[1.0, 0.0, 3.0, 0.0], i: newSeq[int](0)),
    Numbers(whole: false, shape: @[4], f: @[4.0, 0.0, 4.0, 5.0], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[3], f: @[0.25, 0.75, 0.0], i: newSeq[int](0)))
  result.add Case(name: "drop-null-space", arguments: @[
    Numbers(whole: false, shape: @[3, 3], f: @[9.205, 4.808, 0.037, 4.808, 3.693, -1.209, 0.037, -1.209, 4.038], i: newSeq[int](0)),
    Numbers(whole: false, shape: @[3], f: @[0.5, 0.0, 2.0], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[3, 2], f: @[9.205, 0.037, 4.808, -1.209, 0.037, 4.038], i: newSeq[int](0)))
  result.add Case(name: "sort-eigenvectors", arguments: @[
    Numbers(whole: false, shape: @[3, 3], f: @[9.205, 4.808, 0.037, 4.808, 3.693, -1.209, 0.037, -1.209, 4.038], i: newSeq[int](0)),
    Numbers(whole: false, shape: @[3], f: @[0.5, 0.0, 2.0], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[3, 3], f: @[0.037, 9.205, 4.808, -1.209, 4.808, 3.693, 4.038, 0.037, -1.209], i: newSeq[int](0)))
  result.add Case(name: "decode-labels", arguments: @[
    Numbers(whole: true, shape: @[3], f: newSeq[float](0), i: @[10, 20, 30]),
    Numbers(whole: true, shape: @[4], f: newSeq[float](0), i: @[0, 1, 2, 1])],
    answer: Numbers(whole: true, shape: @[4], f: newSeq[float](0), i: @[10, 20, 30, 20]))
  result.add Case(name: "some-columns", arguments: @[
    Numbers(whole: false, shape: @[4, 3], f: @[1.764, 0.4, 0.979, 2.241, 1.868, -0.977, 0.95, -0.151, -0.103, 0.411, 0.144, 1.454], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[4, 2], f: @[0.979, 1.764, -0.977, 2.241, -0.103, 0.95, 1.454, 0.411], i: newSeq[int](0)))
  result.add Case(name: "marginal-covariance", arguments: @[
    Numbers(whole: false, shape: @[3, 3], f: @[9.205, 4.808, 0.037, 4.808, 3.693, -1.209, 0.037, -1.209, 4.038], i: newSeq[int](0)),
    Numbers(whole: true, shape: @[2], f: newSeq[float](0), i: @[2, 0])],
    answer: Numbers(whole: false, shape: @[2, 2], f: @[4.038, 0.037, 0.037, 9.205], i: newSeq[int](0)))
  result.add Case(name: "cross-entropy", arguments: @[
    Numbers(whole: false, shape: @[4, 3], f: @[0.7, 0.2, 0.1, 0.1, 0.8, 0.1, 0.3, 0.3, 0.4, 0.25, 0.5, 0.25], i: newSeq[int](0)),
    Numbers(whole: true, shape: @[4], f: newSeq[float](0), i: @[0, 1, 2, 1])],
    answer: Numbers(whole: false, shape: newSeq[int](0), f: @[0.5473141019217607], i: newSeq[int](0)))
  result.add Case(name: "responsibilities", arguments: @[
    Numbers(whole: false, shape: @[4, 3], f: @[0.7, 0.2, 0.1, 0.1, 0.8, 0.1, 0.3, 0.3, 0.4, 0.25, 0.5, 0.25], i: newSeq[int](0)),
    Numbers(whole: true, shape: @[4], f: newSeq[float](0), i: @[0, 1, 2, 1])],
    answer: Numbers(whole: false, shape: @[4, 3], f: @[1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 1.0, 0.0], i: newSeq[int](0)))
  result.add Case(name: "last-axis-steps", arguments: @[
    Numbers(whole: false, shape: @[2, 3, 4], f: @[0.0, 1.0, 4.0, 9.0, 16.0, 25.0, 36.0, 49.0, 64.0, 81.0, 100.0, 121.0, 144.0, 169.0, 196.0, 225.0, 256.0, 289.0, 324.0, 361.0, 400.0, 441.0, 484.0, 529.0], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[2, 3, 3], f: @[1.0, 3.0, 5.0, 9.0, 11.0, 13.0, 17.0, 19.0, 21.0, 25.0, 27.0, 29.0, 33.0, 35.0, 37.0, 41.0, 43.0, 45.0], i: newSeq[int](0)))
  result.add Case(name: "columns-of-points", arguments: @[
    Numbers(whole: false, shape: @[2, 3, 4], f: @[0.0, 1.0, 4.0, 9.0, 16.0, 25.0, 36.0, 49.0, 64.0, 81.0, 100.0, 121.0, 144.0, 169.0, 196.0, 225.0, 256.0, 289.0, 324.0, 361.0, 400.0, 441.0, 484.0, 529.0], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[2, 3, 4, 2], f: @[0.0, 0.0, 1.0, 10.0, 4.0, 40.0, 9.0, 90.0, 16.0, 160.0, 25.0, 250.0, 36.0, 360.0, 49.0, 490.0, 64.0, 640.0, 81.0, 810.0, 100.0, 1000.0, 121.0, 1210.0, 144.0, 1440.0, 169.0, 1690.0, 196.0, 1960.0, 225.0, 2250.0, 256.0, 2560.0, 289.0, 2890.0, 324.0, 3240.0, 361.0, 3610.0, 400.0, 4000.0, 441.0, 4410.0, 484.0, 4840.0, 529.0, 5290.0], i: newSeq[int](0)))
  result.add Case(name: "analytic-signal", arguments: @[
    Numbers(whole: false, shape: @[2, 3, 4], f: @[0.0, 1.0, 4.0, 9.0, 16.0, 25.0, 36.0, 49.0, 64.0, 81.0, 100.0, 121.0, 144.0, 169.0, 196.0, 225.0, 256.0, 289.0, 324.0, 361.0, 400.0, 441.0, 484.0, 529.0], i: newSeq[int](0))],
    answer: Numbers(whole: false, shape: @[2, 3, 4], f: @[0.0, 2.0, 4.0, 0.0, 16.0, 50.0, 36.0, 0.0, 64.0, 162.0, 100.0, 0.0, 144.0, 338.0, 196.0, 0.0, 256.0, 578.0, 324.0, 0.0, 400.0, 882.0, 484.0, 0.0], i: newSeq[int](0)))
