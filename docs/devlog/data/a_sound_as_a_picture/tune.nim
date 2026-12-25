## The tune of the post *Why so many dimensions?*, as an array of nimarray: that post's own
## samples, whole numbers of shape (16000, 2), made into one channel between -1 and 1.
import nimarray
import ../why_many_dimensions/scenes
export scenes.rate

const
  melody* = [523, 659, 784, 1047, 1319, 1047, 784, 659]   ## that file's short notes, in hertz
  drone* = [262, 392]                                     ## and its long ones

include nimarray/compat/canfail

proc theTune*(): Array {.canFail.} =
  ## Both channels added together: 16000 samples.
  let samples = tune()
  let both = reshape(asarray(samples.buffer.items), samples.shape)
  sum(both, axis = 1) / 32768
