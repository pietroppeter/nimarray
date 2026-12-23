## nimarray: a generic array interface for Nim and Nimony, with a reference implementation.
##
## The entry point. There is no array yet: this is the stage (the roadmap says what comes next),
## and the one thing it exports is the version. This file and everything it imports compile on
## Nim 2.4 and on Nimony (decision 0002).

import nimarray/version
export version
