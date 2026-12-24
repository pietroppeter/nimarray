## A toy of Zarr, for the post Labels and chunks: it writes an array of float32 as a Zarr
## store of format 3 (a zarr.json and one file per chunk, not compressed) and reads back only
## the chunks a question needs. Not part of nimarray. Run it with a folder name to write the
## post's example there; check_zarr.py then reads that folder with zarr-python.
import std/[json, os, streams, sequtils, math, strutils]

type ZarrArray* = object
  dir*: string
  dims*: seq[string]      ## the names of the axes (the format has a field for them)
  shape*, chunk*: seq[int]
  filesRead*: int         ## how many chunk files have been opened so far

func position(flat: int; shape: seq[int]): seq[int] =
  result = newSeq[int](shape.len)
  var rest = flat
  for i in countdown(shape.high, 0):
    result[i] = rest mod shape[i]
    rest = rest div shape[i]

func flat(position, shape: seq[int]): int =
  for i in 0 ..< shape.len: result = result * shape[i] + position[i]

func chunkFile(z: ZarrArray; index: seq[int]): string =
  ## The format's default name for a chunk: c/0/1 is the chunk 0 along the first axis and 1
  ## along the second.
  z.dir / "c" / index.mapIt($it).join("/")

proc writeZarr*(dir: string; dims: seq[string]; shape, chunk: seq[int]; data: seq[float32]): ZarrArray =
  ## Writes the description, then every chunk as plain little-endian float32.
  doAssert cpuEndian == littleEndian and data.len == shape.prod
  result = ZarrArray(dir: dir, dims: dims, shape: shape, chunk: chunk)
  createDir dir
  writeFile(dir / "zarr.json", pretty(%*{
    "zarr_format": 3, "node_type": "array",
    "shape": shape, "data_type": "float32",
    "chunk_grid": {"name": "regular", "configuration": {"chunk_shape": chunk}},
    "chunk_key_encoding": {"name": "default", "configuration": {"separator": "/"}},
    "fill_value": 0.0,
    "codecs": [{"name": "bytes", "configuration": {"endian": "little"}}],
    "dimension_names": dims}))
  let grid = toSeq(0 ..< shape.len).mapIt((shape[it] + chunk[it] - 1) div chunk[it])
  for c in 0 ..< grid.prod:
    let index = position(c, grid)
    createDir result.chunkFile(index).parentDir
    let file = newFileStream(result.chunkFile(index), fmWrite)
    for i in 0 ..< chunk.prod:
      # every chunk has the full chunk shape: past the edge of the array it holds the fill value
      let inChunk = position(i, chunk)
      let p = toSeq(0 ..< shape.len).mapIt(index[it] * chunk[it] + inChunk[it])
      let inside = toSeq(0 ..< shape.len).allIt(p[it] < shape[it])
      file.write(if inside: data[flat(p, shape)] else: 0'f32)
    file.close()

proc openZarr*(dir: string): ZarrArray =
  ## Reads the description. This toy understands one kind of store: its own.
  let meta = parseFile(dir / "zarr.json")
  doAssert meta["zarr_format"].getInt == 3 and meta["data_type"].getStr == "float32"
  doAssert meta["codecs"].len == 1 and meta["codecs"][0]["name"].getStr == "bytes",
    "this toy cannot decompress"
  ZarrArray(dir: dir, dims: meta["dimension_names"].to(seq[string]), shape: meta["shape"].to(seq[int]),
            chunk: meta["chunk_grid"]["configuration"]["chunk_shape"].to(seq[int]))

proc read*(z: var ZarrArray; first, last: seq[int]): seq[float32] =
  ## The values from `first` to `last` (included) along each axis, row by row. Only the chunk
  ## files that hold some of them are opened.
  let shape = toSeq(0 ..< z.shape.len).mapIt(last[it] - first[it] + 1)
  result = newSeq[float32](shape.prod)
  let firstChunk = toSeq(0 ..< shape.len).mapIt(first[it] div z.chunk[it])
  let chunks = toSeq(0 ..< shape.len).mapIt(last[it] div z.chunk[it] - firstChunk[it] + 1)
  for c in 0 ..< chunks.prod:
    let index = toSeq(0 ..< shape.len).mapIt(firstChunk[it] + position(c, chunks)[it])
    let file = newFileStream(z.chunkFile(index), fmRead)
    inc z.filesRead
    for i in 0 ..< z.chunk.prod:
      let value = file.readFloat32()
      let inChunk = position(i, z.chunk)
      let p = toSeq(0 ..< shape.len).mapIt(index[it] * z.chunk[it] + inChunk[it] - first[it])
      if toSeq(0 ..< shape.len).allIt(p[it] >= 0 and p[it] < shape[it]):
        result[flat(p, shape)] = value
    file.close()

func example*(): seq[float32] =
  ## The post's example: 6 days by 4 cities, the value at (day, city) is day * 10 + city.
  for day in 0 ..< 6:
    for city in 0 ..< 4: result.add float32(day * 10 + city)

when isMainModule:
  discard writeZarr(paramStr(1), @["time", "city"], @[6, 4], @[3, 2], example())
