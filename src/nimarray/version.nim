## The version of nimarray, in one place (`nimarray.nimble` says the same).

const nimarrayVersion* = "0.1.2"
  ## The version of nimarray, as `major.minor.patch`.
  ##
  ## ```nim
  ## echo nimarrayVersion
  ## ```
  ## ```text
  ## 0.1.2
  ## ```

const nimarrayAbi* = 1
  ## The number of the C interface (`src/nimarray/nimarray.h`). It changes whenever a program built
  ## against the old one would go wrong with the new one, and a program that links the library
  ## checks it when it starts.
  ##
  ## ```nim
  ## echo nimarrayAbi
  ## ```
  ## ```text
  ## 1
  ## ```
