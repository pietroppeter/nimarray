## The module a program has on its path when it is built with `-d:nimarrayBackends=...`: it
## imports and exports the module of each backend the switch names. nimarray imports it by
## this name. Here the program is the tests, and the backend is `tally`.
import tally
export tally
