## port-part-of: scipy/integrate/_ivp/rk.py, common.py and ivp.py (SciPy 1.18.1)
##
## Second candidate: from where things are and how they change, where are they later? SciPy's
## `scipy.integrate.solve_ivp` with its default method, RK45, which chooses its own steps.
## Left out: events, `dense_output`, `max_step`, `first_step`, the other five methods.
import std/math
import nimarray

include nimarray/compat/canfail

type
  Change* = proc (t: float; y: Array): Array {.closure, canFail.}
    ## How fast each item of `y` changes at the time `t`.

  Walk* = object
    ## What `solveIvp` answers: the times, a column of `y` for each, and how often it asked.
    t*, y*: Array
    nfev*: int
    success*: bool

const stages = 6

proc tableA(): Array {.canFail.} =
  result = asarray(@[
    @[0.0, 0.0, 0.0, 0.0, 0.0],
    @[1.0/5.0, 0.0, 0.0, 0.0, 0.0],
    @[3.0/40.0, 9.0/40.0, 0.0, 0.0, 0.0],
    @[44.0/45.0, -56.0/15.0, 32.0/9.0, 0.0, 0.0],
    @[19372.0/6561.0, -25360.0/2187.0, 64448.0/6561.0, -212.0/729.0, 0.0],
    @[9017.0/3168.0, -355.0/33.0, 46732.0/5247.0, 49.0/176.0, -5103.0/18656.0]])

proc tableP(): Array {.canFail.} =
  result = asarray(@[
    @[1.0, -8048581381.0/2820520608.0, 8663915743.0/2820520608.0, -12715105075.0/11282082432.0],
    @[0.0, 0.0, 0.0, 0.0],
    @[0.0, 131558114200.0/32700410799.0, -68118460800.0/10900136933.0, 87487479700.0/32700410799.0],
    @[0.0, -1754552775.0/470086768.0, 14199869525.0/1410260304.0, -10690763975.0/1880347072.0],
    @[0.0, 127303824393.0/49829197408.0, -318862633887.0/49829197408.0, 701980252875.0/199316789632.0],
    @[0.0, -282668133.0/205662961.0, 2019193451.0/616988883.0, -1453857185.0/822651844.0],
    @[0.0, 40617522.0/29380423.0, -110615467.0/29380423.0, 69997945.0/29380423.0]])

proc rms(x: Array): float {.canFail.} =
  result = toFloat(sqrt(sum(x * x))) / sqrt(float(size(x)))

proc firstStep(f: Change; t0, tEnd: float; y0, f0: Array; rtol, atol: float): float {.canFail.} =
  # a guess from how large y is and how fast it changes
  let length = tEnd - t0
  let scale = atol + abs(y0) * rtol
  let d0 = rms(y0 / scale)
  let d1 = rms(f0 / scale)
  var h0 = if d0 < 1e-5 or d1 < 1e-5: 1e-6 else: 0.01 * d0 / d1
  h0 = min(h0, length)
  let f1 = f(t0 + h0, y0 + h0 * f0)
  let d2 = rms((f1 - f0) / scale) / h0
  let h1 = if d1 <= 1e-15 and d2 <= 1e-15: max(1e-6, h0 * 1e-3) else: pow(0.01 / max(d1, d2), 1.0/5.0)
  result = min(min(100 * h0, h1), length)

proc solveIvp*(f: Change; t0, tEnd: float; y0: Array; rtol: float = 1e-3; atol: float = 1e-6;
               at: seq[float] = @[]): Walk {.canFail.} =
  ## Follows `y` from `y0` at the time `t0` to the time `tEnd`, later than `t0`. The answer has every step
  ## it took, or, with `at`, the times asked for.
  let A = tableA()
  let P = tableP()
  let B = asarray(@[35.0/384.0, 0.0, 500.0/1113.0, 125.0/192.0, -2187.0/6784.0, 11.0/84.0])
  let E = asarray(@[-71.0/57600.0, 0.0, 71.0/16695.0, -71.0/1920.0, 17253.0/339200.0, -22.0/525.0, 1.0/40.0])
  let C = @[0.0, 1.0/5.0, 3.0/10.0, 4.0/5.0, 8.0/9.0, 1.0]
  var t = t0
  var y = y0
  var fy = f(t, y)
  var nfev = 2
  var h = firstStep(f, t0, tEnd, y, fy, rtol, atol)
  let K = zeros(@[stages + 1, size(y)])        # a row for each time the function is asked
  var times: seq[float] = @[]
  var places: seq[Array] = @[]
  var asked = 0
  if at.len == 0:
    times.add t
    places.add y
  var success = true

  while t < tEnd:
    let tiny = 10 * (toFloat(nextafter(asarray(t), asarray(Inf))) - t)
    h = max(h, tiny)
    var rejected = false
    while true:
      if h < tiny:
        success = false
        break
      let later = min(t + h, tEnd)
      h = later - t
      K[0] = fy
      for s in 1 ..< stages:
        K[s] = f(t + C[s] * h, y + K[0 ..< s].T ∙ A[s, 0 ..< s] * h)
      let yNew = y + h * K[0 ..< stages].T ∙ B
      let fNew = f(t + h, yNew)
      K[stages] = fNew
      nfev = nfev + stages
      let scale = atol + maximum(abs(y), abs(yNew)) * rtol
      let error = rms(K.T ∙ E * h / scale)
      if error < 1:
        var factor = if error == 0: 10.0 else: min(10.0, 0.9 * pow(error, -1.0/5.0))
        if rejected: factor = min(1.0, factor)
        if at.len == 0:
          times.add later
          places.add yNew
        else:
          let first = asked
          while asked < at.len and at[asked] <= later: inc asked
          if asked > first:                    # the times between two steps, from a polynomial
            let x = (asarray(at[first ..< asked]) - t) / h
            let powers = cumulativeProd(tile(x, @[4, 1]), axis = 0)
            places.add h * (K.T ∙ P) ∙ powers + y[_, newaxis]
        t = later
        y = yNew
        fy = fNew
        h = h * factor
        break
      h = h * max(0.2, 0.9 * pow(error, -1.0/5.0))
      rejected = true
    if not success: break
  result = Walk(t: asarray(if at.len == 0: times else: at[0 ..< asked]),
                y: if at.len == 0: stack(places, axis = 1) else: concat(places, axis = 1), nfev: nfev, success: success)
