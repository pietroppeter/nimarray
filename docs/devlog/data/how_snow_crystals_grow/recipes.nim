## The crystals of Gravner and Griffeath's model that the post shows, each with the numbers of the paper's appendix
## ("Parameter values used in figures") and the figure they come from. grow.nim grows them; the page reads what it wrote.
import nimarray
import gravner_griffeath

type Recipe* = object
  name*: string      ## the file in crystals/
  title*: string     ## what the paper calls it
  figure*: string    ## where it is in the paper
  n*: Numbers
  air*: bool         ## whether the file keeps the vapour around the crystal too

func numbers(rho, beta, alpha, theta, kappa, mu, gamma: float): Numbers =
  Numbers(rho: rho, beta: beta, alpha: alpha, theta: theta, kappa: kappa, mu: mu, gamma: gamma)

const allRecipes* = [
  Recipe(name: "dendrite", title: "a stellar dendrite", figure: "2, bottom right", n: numbers(0.64, 1.6, 0.21, 0.0205, 0.07, 0.015, 0.00005), air: true),
  Recipe(name: "star", title: "a simple star", figure: "13, left", n: numbers(0.65, 1.75, 0.2, 0.026, 0.15, 0.015, 0.0001)),
  Recipe(name: "plate_ends", title: "a star with plate ends", figure: "13, middle", n: numbers(0.36, 1.09, 0.01, 0.0745, 0.0001, 0.14, 0.00001)),
  Recipe(name: "dendrite_ends", title: "a plate with dendrite ends", figure: "13, right", n: numbers(0.38, 1.06, 0.35, 0.112, 0.001, 0.14, 0.0006)),
  Recipe(name: "ribs", title: "a plate with ribs", figure: "14, right", n: numbers(0.37, 1.09, 0.02, 0.09, 0.003, 0.12, 0.000001)),
  Recipe(name: "primitive", title: "one threshold only", figure: "4", n: numbers(0.58, 3.2, 0, 0, 0, 0, 0)),
  Recipe(name: "vapour_40", title: "vapour 0.40", figure: "9", n: numbers(0.40, 1.3, 0.08, 0.025, 0.003, 0.07, 0.00005)),
  Recipe(name: "vapour_45", title: "vapour 0.45", figure: "9", n: numbers(0.45, 1.3, 0.08, 0.025, 0.003, 0.07, 0.00005)),
  Recipe(name: "vapour_50", title: "vapour 0.50", figure: "9", n: numbers(0.50, 1.3, 0.08, 0.025, 0.003, 0.07, 0.00005)),
  Recipe(name: "melting_04", title: "melting 0.04", figure: "12", n: numbers(0.5, 1.4, 0.1, 0.005, 0.001, 0.04, 0.001)),
  Recipe(name: "melting_09", title: "melting 0.09", figure: "12", n: numbers(0.5, 1.4, 0.1, 0.005, 0.001, 0.09, 0.001)),
]

proc recipe*(name: string): Recipe {.raises: ArrayError.} =
  for r in allRecipes:
    if r.name == name: return r
  fail("no recipe " & name)
