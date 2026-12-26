## The module a program has on its path when it is built with `-d:narryBackends=...`: it
## imports and exports the module of each backend the switch names. narry imports it by
## this name. Here the program is the tests, and the backends are `tally`, `half`, or both: `tally,half`.
const narryBackends {.strdefine.} = ""
when narryBackends == "tally" or narryBackends == "tally,half":
  import tally
  export tally
when narryBackends == "half" or narryBackends == "tally,half":
  import half
  export half
