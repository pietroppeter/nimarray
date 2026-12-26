## The browser's loudspeaker for an array of samples between -1 and 1 (`nim js` only). Nothing
## here plays by itself: app.nim calls `play` when a button is pressed.
import nimarray
import loudspeaker
export silence

proc play*(sound: Array; rate: int; moved: proc (part: float); ended: proc ()) =
  ## Plays the sound once. `moved` hears how much of it has been heard, from 0 to 1.
  playSamples(@[toFloats(sound)], rate, moved, ended)
