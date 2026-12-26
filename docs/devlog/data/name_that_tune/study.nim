## How often the right song is named, and what the votes are when it cannot be: writes study.json for the post *Name that tune*.
## It is run once, not when the page is built (three minutes on four cores): `sh study.sh`. The library is the twelve melodies and 488 invented songs.
import std/[json, os, strutils]
import nimarray
import tunes, shazam, telephone

const invented = 488

proc noisy(rng: RandomState; clip: Array; noise: float): Array =
  if noise == 0.0: clip else: inNoise(clip, noise, rng)

when isMainModule:
  let part = paramStr(1)
  var sounds: seq[Array]
  var names: seq[string]
  for s in songs:
    sounds.add play(s)
    names.add s.name
  let maker = randomState(2003)
  for i in 0 ..< invented:
    sounds.add invent(maker)
    names.add "invented " & $i
  var pairs: seq[Pairs]
  var seconds = 0.0
  for s in sounds:
    pairs.add pairsOf(s)
    seconds += float(s.shape[0]) / float(rate)
  let twelve = library(pairs[0 ..< songs.len], names[0 ..< songs.len])
  let big = library(pairs, names)
  let rng = randomState(parseInt(part) + 7)
  var res = %*{"about": "Written by study.nim (study.sh), for the post Name that tune."}

  proc clipOf(i: int; long: float): Array =
    let n = int(long * float(rate))
    let start = rng.randint(sounds[i].shape[0] - n)
    sounds[i][start ..< start + n]

  const noises = [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0, 10.0, 12.0]
  const tries = 240
  proc rates(lib: Library; long: float; crowd = false): JsonNode =
    ## For each noise, the part of `tries` clips that are named right, of songs all over the library.
    result = newJArray()
    for noise in noises:
      var right = 0
      for t in 0 ..< tries:
        let i = t * lib.names.len div tries
        let clip = clipOf(i, long)
        var heard = clip
        if crowd:
          # four other songs at once, each as loud as the others
          var others = zeros(clip.shape[0])
          for k in 1 .. 4:
            let o = clipOf((i + 97 * k) mod sounds.len, long)
            others += o / loudness(o)
          heard = clip + noise * loudness(clip) * others / loudness(others)
        else: heard = noisy(rng, clip, noise)
        if winner(vote(lib, pairsOf(heard))) == i: inc right
      result.add %(float(right) / tries)

  case part
  of "1":
    res["songs"] = %big.names.len
    res["hours"] = %(seconds / 3600)
    res["pairs"] = %big.key.shape[0]
    res["pairsTwelve"] = %twelve.key.shape[0]
    res["noises"] = %noises
    res["tries"] = %tries
    res["1"] = rates(big, 1.0)
    res["2"] = rates(big, 2.0)
  of "2":
    res["4"] = rates(big, 4.0)
  of "3":
    res["8"] = rates(big, 8.0)
  of "4":
    res["twelve 4"] = rates(twelve, 4.0)
    # how often the rule of `sure` names a song that is not in the library, and how often it lets a right one through
    let without = library(pairs[0 ..< 250], names[0 ..< 250])
    var (named, kept, mistaken) = (0, 0, 0)
    for i in 0 ..< 500:
      let v = vote(without, pairsOf(noisy(rng, clipOf(i, 4.0), 2.0)))
      if sure(v):
        if i >= 250: inc named
        elif winner(v) == i: inc kept
        else: inc mistaken
    res["strangers named"] = %(float(named) / 250)
    res["right and sure"] = %(float(kept) / 250)
    res["wrong and sure"] = %(float(mistaken) / 250)
    # and the tunes played again, a little otherwise
    var again = newJArray()
    for (name, higher, faster, bright) in [("the same recording", 0.0, 1.0, 0.0), ("1% faster", 0.0, 1.01, 0.0), ("3% faster", 0.0, 1.03, 0.0),
        ("10% faster", 0.0, 1.1, 0.0), ("a quarter of a half tone higher", 0.25, 1.0, 0.0), ("a half tone higher", 1.0, 1.0, 0.0), ("on another instrument", 0.0, 1.0, 0.6)]:
      var right = 0
      var votes: seq[int]
      for i, s in songs:
        var other = s
        if bright > 0.0:
          other.bright = (if s.bright > 0.6: 0.3 else: 0.9)
          other.rings = (if s.rings > 0.4: 0.25 else: 0.7)
        let sound = play(other, higher, faster)
        for k in 0 ..< 5:
          let start = rng.randint(sound.shape[0] - 4 * rate)
          let v = vote(big, pairsOf(sound[start ..< start + 4 * rate]))
          if winner(v) == i: inc right
          votes.add toInt(v.count[i])
      again.add %*{"how": name, "right": float(right) / float(songs.len * 5), "votes": toFloat(mean(asarray(votes, dtFloat64)))}
    res["again"] = again
  of "5":
    res["crowd 4"] = rates(big, 4.0, crowd = true)
    # two songs at once: are both among the first two?
    var both = 0
    for t in 0 ..< tries:
      let (i, j) = (t * 2, (t * 2 + 101) mod sounds.len)
      let (a, b) = (clipOf(i, 4.0), clipOf(j, 4.0))
      let count = vote(big, pairsOf(a / loudness(a) + b / loudness(b))).count
      let first = toInts(argsort(count, descending = true)[0 ..< 2])
      if i in first and j in first: inc both
    res["both"] = %(float(both) / tries)
    # telephone keys read wrong, by noise
    var wrong = newJArray()
    const digits = "012345678901234567890123456789012345678901234567890123456789"
    let clean = dial(digits)
    let tone = loudness(clean[0 ..< pressed])
    for noise in noises:
      var bad = 0
      for t in 0 ..< 50:
        let read = numberIn(clean + noise * tone * rng.randn(clean.shape[0]))
        for k in 0 ..< digits.len:
          if read[k] != digits[k]: inc bad
      wrong.add %(float(bad) / float(50 * digits.len))
    res["keysWrong"] = wrong
  else: discard
  writeFile(paramStr(2), $res)
