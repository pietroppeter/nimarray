## The version of narry, in one place (`narry.nimble` says the same).

const narryVersion* = "0.1.2"
  ## The version of narry, as `major.minor.patch`.
  ##
  ## ```nim
  ## echo narryVersion
  ## ```
  ## ```text
  ## 0.1.2
  ## ```

const narryAbi* = 1
  ## The number of the C interface (`src/narry/narry.h`). It changes whenever a program built
  ## against the old one would go wrong with the new one, and a program that links the library
  ## checks it when it starts.
  ##
  ## ```nim
  ## echo narryAbi
  ## ```
  ## ```text
  ## 1
  ## ```
