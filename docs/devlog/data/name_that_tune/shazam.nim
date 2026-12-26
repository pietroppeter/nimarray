## Names a song from a few seconds of it, the way Avery Wang described for Shazam in 2003, in whole arrays: the strengths of a sound, its
## stars, the pairs of stars, a library of pairs in order, and the vote. It is nimarray used as any program would use it.
when defined(nimony): import std/syncio
import nimarray

const
  piece* = 1024                  ## samples in one column of the picture: 128 ms
  hop* = 256                     ## samples from a column to the next: 32 ms
  aroundTime* = 7                ## a star is the strongest of the columns this near
  aroundPitch* = 15              ## and of the rows this near
  farthest* = 64                 ## a pair is at most this many columns long, 2 seconds
  widest* = 128                  ## and this many rows high, 1000 hertz

type
  Stars* = object                ## the strongest places of a sound: a column and a row for each
    time*, pitch*: Array
  Pairs* = object                ## one number for each pair of stars, and the column of its first star
    key*, time*: Array
  Library* = object              ## every pair of every song, in the order of the keys
    key*, song*, time*: Array
    names*: seq[string]
  Votes* = object
    count*: Array                ## for each song, the most pairs that agree on one starting place
    start*: Array                ## and that place, in columns

proc strengths*(sound: Array): Array {.raises: ArrayError.} =
  ## How strong each pitch is in each piece: an array (pieces, pitches).
  let hill = 0.5 - 0.5 * cos(2.0 * pi * arange(piece) / piece)
  let starts = arange(0, sound.shape[0] - piece + 1, hop)
  abs(rfft(sound[starts[_, newaxis] + arange(piece)] * hill))

proc largestAround*(x: Array; reach: int): Array {.raises: ArrayError.} =
  ## For each item of each row, the largest of the items up to `reach` places before and after it.
  let long = x.shape[1]
  let edge = zeros([x.shape[0], reach], like = x)
  let wide = concat([edge, x, edge], axis = 1)
  result = x
  for i in 0 .. 2 * reach: result = maximum(result, wide[_, i ..< i + long])

proc starsOf*(strength: Array): Stars {.raises: ArrayError.} =
  ## The places that are the strongest of their neighbourhood.
  let around = largestAround(largestAround(strength, aroundPitch).T, aroundTime).T
  let at = nonzero(logicalAnd(strength == around, strength > 1e-3 * max(strength)))
  Stars(time: at[0], pitch: at[1])

proc pairsOf*(s: Stars): Pairs {.raises: ArrayError.} =
  ## Every star with the stars that follow it closely: the pitch of the first, how far up the second is, and how much later, in one number.
  let later = s.time - s.time[_, newaxis]
  let higher = s.pitch - s.pitch[_, newaxis]
  let near = nonzero(logicalAnd(logicalAnd(later >= 1, later <= farthest), abs(higher) <= widest))
  let (first, second) = (near[0], near[1])
  let up = s.pitch[second] - s.pitch[first] + widest
  Pairs(key: (s.pitch[first] * 512 + up) * 128 + s.time[second] - s.time[first], time: s.time[first])

proc pairsOf*(sound: Array): Pairs {.raises: ArrayError.} = pairsOf(starsOf(strengths(sound)))

proc library*(songs: seq[Pairs]; names: seq[string]): Library {.raises: ArrayError.} =
  ## The pairs of all the songs in one list, sorted by key.
  var (keys, times, which) = (newSeq[Array](), newSeq[Array](), newSeq[Array]())
  for i, p in songs:
    keys.add p.key
    times.add p.time
    which.add full([p.key.shape[0]], i)
  let key = concat(keys)
  let order = argsort(key)
  Library(key: key[order], song: concat(which)[order], time: concat(times)[order], names: names)

proc matches*(lib: Library; heard: Pairs): tuple[song, there, here: Array] {.raises: ArrayError.} =
  ## Every pair heard, with every pair of the library that has the same key: the song, the column there, the column here.
  let first = searchsorted(lib.key, heard.key)
  let found = searchsorted(lib.key, heard.key, side = "right") - first
  let before = cumulativeSum(found) - found
  let at = arange(toInt(sum(found))) + repeat(first - before, found)
  (song: lib.song[at], there: lib.time[at], here: repeat(heard.time, found))

proc vote*(lib: Library; heard: Pairs): Votes {.raises: ArrayError.} =
  ## If the song is right, all its pairs say that the listening began at the same place of it. So count, for each song, the
  ## pairs that agree on a place.
  let m = matches(lib, heard)
  let n = lib.names.len
  const places = 1 shl 20
  if m.song.shape[0] == 0: return Votes(count: zeros([n], dtInt64), start: zeros([n], dtInt64))
  let (ballots, votes) = uniqueCounts(m.song * places + (m.there - m.here + places div 2))
  # in the order of the songs, and of the votes in each song: the last of a song is its best
  let order = argsort(ballots // places * places + votes)
  let (song, place) = (ballots[order] // places, ballots[order] % places - places div 2)
  let last = maximum(searchsorted(song, arange(n), side = "right") - 1, 0)
  let there = song[last] == arange(n)
  Votes(count: where(there, votes[order][last], 0), start: where(there, place[last], 0))

proc winner*(v: Votes): int {.raises: ArrayError.} = toInt(argmax(v.count))

proc sure*(v: Votes): bool {.raises: ArrayError.} =
  ## Whether the winner may be named: it has at least five votes, and twice as many as the next song.
  let count = toInts(sort(v.count, descending = true))
  count[0] >= 5 and count[0] >= 2 * count[1]

proc agreeing*(heard, song: Stars; start: int): Array {.raises: ArrayError.} =
  ## Which stars heard are stars of the song too, when the listening began at column `start` of it.
  isin((heard.time + start) * 1024 + heard.pitch, song.time * 1024 + song.pitch)

proc upTo*(s: Stars; column: int): Stars {.raises: ArrayError.} =
  ## The stars before a column.
  let some = s.time < column
  Stars(time: s.time[some], pitch: s.pitch[some])
