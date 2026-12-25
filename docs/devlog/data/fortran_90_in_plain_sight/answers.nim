## What gfortran answers to the examples and to the Ising program of the Fortran 90 standard.
## Written by run_fortran.sh; numbers in the order nimarray reads them, true as 1.
type
  Answer* = object
    name*, shape*, numbers*: string
  Turn* = object
    ## The cube after some turns: how many spins are up, and how many of the 5184 pairs of
    ## neighbours agree.
    turn*, up*, alike*: int

const compiler* = "GNU Fortran (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0"

const answerList* = [
  Answer(name: "fourier", shape: "", numbers: "2.6443034865698212E-01"),
  Answer(name: "horner", shape: "3", numbers: "1.4379999999999999E+00   1.3250000000000002E+00   3.9119999999999999E+00"),
  Answer(name: "sumOfProducts", shape: "", numbers: "3.2000000000000000E+01"),
  Answer(name: "productOfSums", shape: "", numbers: "9.0000000000000000E+01"),
  Answer(name: "residuals", shape: "", numbers: "5.0000000000000003E-02"),
  Answer(name: "factorial", shape: "", numbers: "720"),
  Answer(name: "largestRow", shape: "", numbers: "1.8000000000000000E+01"),
  Answer(name: "timesMatrix", shape: "2 2", numbers: "14 20 20 29"),
  Answer(name: "topScores", shape: "3", numbers: "90 80 66"),
  Answer(name: "howManyAbove", shape: "", numbers: "6"),
  Answer(name: "oneAllAbove", shape: "", numbers: "0"),
  Answer(name: "chosen", shape: "2 3", numbers: "1 3 5 7 4 6"),
  Answer(name: "gathered", shape: "2", numbers: "9 7"),
  Answer(name: "backwards", shape: "5", numbers: "9 7 5 3 1"),
  Answer(name: "logarithms", shape: "4", numbers: "-6.9314718055994529E-01  -5.5214609178622460E+00   0.0000000000000000E+00  -6.2146080984221914E+00"),
  Answer(name: "shifted", shape: "6", numbers: "3 4 5 6 1 2"),
  Answer(name: "smallTerms", shape: "", numbers: "5.7623882993707368E-03"),
  Answer(name: "positives", shape: "", numbers: "6.9999999999999996E-01"),
  Answer(name: "lowestAbove", shape: "", numbers: "66"),
  Answer(name: "whereLargest", shape: "2", numbers: "3 2"),
  Answer(name: "shiftedEach", shape: "3 3", numbers: "3 1 2 5 6 4 7 8 9"),
  Answer(name: "shiftedOff", shape: "6", numbers: "99 99 1 2 3 4"),
  Answer(name: "gatheredPadded", shape: "6", numbers: "9 7 6 8 10 12"),
  Answer(name: "scattered", shape: "3 3", numbers: "1 2 0 1 1 0 0 0 3"),
  Answer(name: "copies", shape: "3 3", numbers: "2 3 4 2 3 4 2 3 4"),
  Answer(name: "padded", shape: "2 4", numbers: "1 2 3 4 5 6 0 0"),
  Answer(name: "byColumns", shape: "2 3", numbers: "1 3 5 2 4 6"),
  Answer(name: "rowsAndColumns", shape: "3 4", numbers: "1 0 0 2 15 14 14 16 8 7 7 9"),
]

const isingAsPrinted* = [
  Turn(turn: 0, up: 874, alike: 2620),
  Turn(turn: 1, up: 870, alike: 2042),
  Turn(turn: 2, up: 856, alike: 1580),
  Turn(turn: 20, up: 864, alike: 928),
  Turn(turn: 21, up: 864, alike: 928),
  Turn(turn: 200, up: 864, alike: 928),
]

const isingShared* = [
  Turn(turn: 0, up: 874, alike: 2620),
  Turn(turn: 1, up: 869, alike: 2024),
  Turn(turn: 2, up: 873, alike: 1596),
  Turn(turn: 20, up: 860, alike: 868),
  Turn(turn: 21, up: 868, alike: 868),
  Turn(turn: 200, up: 860, alike: 868),
]
