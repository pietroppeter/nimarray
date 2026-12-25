## SciPy's L-BFGS-B on functions whose lowest point is known: written by tools/fits.py, do not edit.
## The text is in the referee's format (tools/referee.nim).
const optimizeCases* = """
nimarray-reference 1
numpy 2.5.5
scipy 1.18.1
scikit-learn 1.10.0
function lbfgsb
case bowl
in start float64 4 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000
answer x float64 4 : 3feffffffdbd7f50 3ffffffff35a4b7c 4007ffffffda6e2c 400fffffffef3f24
answer value float64 - : 3d196a3e7c45e7c7
answer steps int64 - : 16
answer evaluations int64 - : 18
answer lowest float64 4 : 3ff0000000000000 4000000000000000 4008000000000000 4010000000000000
end
case rosenbrock
in start float64 2 : bff3333333333333 3ff0000000000000
answer x float64 2 : 3feffffdc9c9e89e 3feffffbd97b5abb
answer value float64 - : 3d88b243f5184b77
answer steps int64 - : 36
answer evaluations int64 - : 44
answer lowest float64 2 : 3ff0000000000000 3ff0000000000000
end
case rosenbrock-ten
in start float64 10 : bff3333333333333 3ff0000000000000 bff3333333333333 3ff0000000000000 bff3333333333333 3ff0000000000000 bff3333333333333 3ff0000000000000 bff3333333333333 3ff0000000000000
answer x float64 10 : 3ff000001fe82145 3ff0000023557bb5 3ff000000d8deecf 3feffffff7a42ba3 3fefffffd8616343 3fefffffd12cc466 3fefffffd7429f35 3fefffffcbb4e865 3fefffffa81c24f5 3fefffff0ffad237
answer value float64 - : 3da6f66d8413ddab
answer steps int64 - : 71
answer evaluations int64 - : 88
answer lowest float64 10 : 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
end
"""
