## devlog: 26 Dec 2026 21:00 side.30 | What happens in a snow globe | A first globe to try. The post around it is being written.
## kind: side
import nimib
import ../blocks

nbInit
nb.usePost()
nbInteractive("globe", "", "**A globe to try.** On a phone, press *Feel my phone* and allow it. Then tilt it slowly, turn it upside down, lay it flat on your hand, shake it, twist it. Snow should fall where down is.")
nbAppScript("data/what_happens_in_a_snow_globe/app.nim")
nbSave
