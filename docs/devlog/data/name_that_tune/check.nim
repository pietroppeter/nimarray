## Checks shazam.nim and telephone.nim: the stars of a sound against plain loops, the vote against plain counting, every song named from
## its middle in a hiss three times as loud, a number read back, and the same answers from a backend that records. Prints one line.
## targets.sh runs it on Nim, on JavaScript and on Nimony; the post runs it when the page is built.
when defined(nimony): import std/syncio
import nimarray
import tunes, shazam, telephone

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc starsByLoops(x: Array): seq[int] {.raises: ArrayError.} =
  ## Column times 1024 plus row, for each star, one comparison at a time.
  result = @[]
  let (pieces, pitches) = (x.shape[0], x.shape[1])
  let v = toFloats(x)
  var most = 0.0
  for a in v: most = max(most, a)
  for t in 0 ..< pieces:
    for p in 0 ..< pitches:
      let here = v[t * pitches + p]
      if here <= 1e-3 * most: continue
      var highest = true
      for a in max(t - aroundTime, 0) .. min(t + aroundTime, pieces - 1):
        for b in max(p - aroundPitch, 0) .. min(p + aroundPitch, pitches - 1):
          if v[a * pitches + b] > here: highest = false
      if highest: result.add t * 1024 + p

proc votesByLoops(songs: seq[Pairs]; heard: Pairs): seq[int] {.raises: ArrayError.} =
  result = @[]
  let (hk, ht) = (toInts(heard.key), toInts(heard.time))
  for s in songs:
    let (k, t) = (toInts(s.key), toInts(s.time))
    var count = newSeq[int](4096)
    var best = 0
    for i in 0 ..< hk.len:
      for j in 0 ..< k.len:
        if hk[i] == k[j]:
          inc count[t[j] - ht[i] + 2048]
          best = max(best, count[t[j] - ht[i] + 2048])
    result.add best

proc checkTunes*(): string {.raises: ArrayError.} =
  var pairs: seq[Pairs] = @[]
  var names: seq[string] = @[]
  var clips: seq[Array] = @[]
  let rng = randomState(12)
  for s in songs:
    let sound = play(s)
    pairs.add pairsOf(sound)
    names.add s.name
    # not a whole number of columns, so the pieces of the clip are never those of the library
    clips.add inNoise(sound[40100 ..< 40100 + 4 * rate], 3.0, rng)
  let lib = library(pairs, names)
  let x = strengths(clips[0])
  let s = starsOf(x)
  sure toInts(s.time * 1024 + s.pitch) == starsByLoops(x), "the stars"
  let few = pairsOf(clips[0][0 ..< 2 * rate])
  sure toInts(vote(lib, few).count) == votesByLoops(pairs, few), "the votes"
  var (named, placed) = (0, 0)
  for i, clip in clips:
    let v = vote(lib, pairsOf(clip))
    if winner(v) == i: inc named
    if abs(toInt(v.start[i]) - 40100 div hop) <= 1: inc placed
  sure named == songs.len, "a song in a hiss"
  sure placed >= 10, "its place"       # two of them have the same phrase earlier, and it may win
  sure numberIn(dial("5550142#*")) == "5550142#*", "the telephone"
  # the backend that records gives the same stars
  let taped = starsOf(asarray(values(x), bkTape))
  sure toInts(taped.time) == toInts(s.time) and toInts(taped.pitch) == toInts(s.pitch), "the tape"
  "tunes: ok"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkTunes()
  try: main()
  except ArrayError as e: echo e.msg
