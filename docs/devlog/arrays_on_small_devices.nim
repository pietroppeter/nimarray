## devlog: 25 Dec 2026 AQ research.13 | Arrays on small devices | What a small device is, which array and tensor libraries run on one, and what they give up to fit. One calculation, written six ways, takes from 0.6 to 371 KB of code. And what nimarray should keep in mind.
## kind: research
import std/[json, math, strformat, strutils]
import nimib
import ../blocks
import nimarray
import data/arrays_on_small_devices/[still, planner, pictures]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "arrays_on_small_devices"
let measured = parseFile(here / "sizes.json")
proc size(program: string): int = measured["programs"][program].getInt
proc adds(build: string): int =
  ## What ulab adds to MicroPython in that build.
  measured["firmware"][build].getInt - measured["firmware"]["alone"].getInt
proc printed(question: string): string =
  ## What ulab answered on the emulated board, from on_a_board.txt.
  for line in readFile(here / "ulab" / "on_a_board.txt").splitLines:
    if line.startsWith(question & ": "): return line[question.len + 2 .. ^1]
  doAssert false, question
proc piece(file, first, last: string): string =
  ## The lines of a file from the one that starts with `first` to the one that starts with `last`.
  var on = false
  for line in readFile(here / file).splitLines:
    if line.strip.startsWith(first): on = true
    if on: result.add line & "\n"
    if on and line.strip.startsWith(last): return result.dedent
  doAssert false, file & ": " & first
let
  ours = measured["nimarray"]["every_dtype"].getInt
  oursFloat32 = measured["nimarray"]["float32"].getInt
let dtypes = 1 + ord(high(DType)) - ord(low(DType))

nbText: &"""
Pietro asked today whether nimarray should keep small devices in mind. This post assumes that you know arrays and
nothing about small devices. It explains what a small device is, reads the libraries that people use there, and builds the same
small calculation with some of them, and with nimarray.

## What we found

- **Array libraries do run on small devices.** [ulab](https://github.com/v923z/micropython-ulab) is the nearest relative of
  nimarray: NumPy's arrays, with shapes, strides, views and a dtype known when the program runs, inside MicroPython.
- **The size of the code is what a general array library has to solve.** One calculation takes {kb(size("dsp"))} KB in the library that
  does the least for you and {kb(size("burn"))} KB in Burn. nimarray takes {kb(ours)}.
- **What makes the difference is when things are decided.** A library that learns the dtype while the program runs must carry the loops
  for every dtype. nimarray is of this kind, and with `float32` alone it takes {kb(oursFloat32)} KB.
- **They all found the same remedy: a list.** The program, or a tool, says which functions it needs, and the rest is left out. ulab has
  {measured["ulab_switches"].getInt} switches for it. ExecuTorch makes lists of functions and of dtypes.
- **Memory is planned, not asked for.** The libraries that run neural networks compute, before the first run, where every array will be. An
  example below goes from 22 to 9.2 KB that way.
- **For nimarray: nothing to change in the interface, and one door to open.** The list of backends is already chosen when a program is built. A list of
  dtypes, and later one of functions, could be chosen the same way.

## What a small device is

A *microcontroller* is a whole computer in one chip: a processor, its memory and the wires that go to buttons, motors and sensors. There is one in
a thermostat, in a toothbrush, in a toy. "Embedded" is the word for programs that live inside such a thing. Here are four, and one that is not
really one:

| Device | Processor | Room for code | Memory |
| --- | --- | ---: | ---: |
| Arduino Uno | 8-bit AVR | 31.5 KB | 2 KB |
| BBC micro:bit, first version | Arm Cortex-M0 | 256 KB | 16 KB |
| BBC micro:bit, second version | Arm Cortex-M4F | 512 KB | 128 KB |
| Raspberry Pi Pico 2 | Arm Cortex-M33 | 4 MB | 520 KB |
| Playdate, a game console | Arm Cortex-M7F | 4 GB of storage | 16 MB |

A laptop has about a million times the memory of a micro:bit of the first version. Five things are different there for an array library:

1. **Two memories.** The code and the constants stay in *flash*, which keeps its content without power and is mostly read. The arrays that change are in *RAM*,
   and there is much less of it. A library is measured twice, in code and in memory.
2. **No system underneath.** No files, no processes, often nobody to ask for memory. A program gets one block of RAM and shares it out by itself.
3. **Asking for memory is risky.** After hours of taking and giving back pieces of different sizes, the free memory is in crumbs: there is enough in
   total, and no place for a large array. On a laptop you start the program again. A thermostat should run for years.
4. **Few kinds of numbers.** The F in the names above means that the chip computes with `float32`. The smaller ones have only whole
   numbers, and compute a float with many instructions. `float64` is slow on almost all of them.
5. **Deadlines.** The data are small, and the answer has to arrive before the next sample does.

ulab's author, Zoltán Vörös, says of the last one why such a library exists at all, in
[the manual](https://github.com/v923z/micropython-ulab/blob/master/docs/manual/source/ulab-intro.rst): "I needed the Fourier transform of a signal
coming from the ADC of the `pyboard`, and all available options were simply too slow." (An ADC turns a voltage into a number.)

## Three kinds of library

| Kind | Who | What you write | What it knows when it is compiled |
| --- | --- | --- | --- |
| **Loops** | CMSIS-DSP, CMSIS-NN (Arm) | a call for each loop, `arm_add_f32(a, b, out, n)` | the type, in the name of the function |
| **Arrays** | ulab, Rust's ndarray and nalgebra | formulas on arrays | ulab: nothing. ndarray: the type, and usually the number of axes. nalgebra: the shape too, if you like |
| **Networks** | TensorFlow Lite Micro, ExecuTorch, TinyMaix | nothing: a model made on a laptop is run | the whole calculation, shapes included |

Burn, in Rust, is on both of the last two rows: arrays in the program, and models brought in from elsewhere. The three kinds also stand on each other. TensorFlow Lite Micro and ExecuTorch
call the loops of CMSIS-NN on an Arm chip.

**Loops.** Arm's two libraries are collections of fast loops, each written for the instructions of its small processors. There is no
array: a pointer and a length, or a matrix that is two sizes and a pointer. Nothing is checked, and
[CMSIS-DSP's README](https://github.com/ARM-software/CMSIS-DSP) says so in a section called *Warning*: use a function in the wrong way and "you may have crashes, out of array accesses". This is the level
of a backend's innermost loop, not of an interface.

**Networks.** TensorFlow Lite Micro is an *interpreter*. The model is a list of steps ("multiply these two, add this") that
sits in flash, and the program walks through it. Its [paper](https://arxiv.org/abs/2010.08678) has the reason: to change the model in a device that was already sold,
you replace the list and not the program. Walking the list costs little, because each step is a long loop: less than 0.1% of the time on a large model, 3 to 4% on a small
one. TinyMaix shows how far down it goes. Its README reports a tiny network that reads handwritten digits on the Arduino Uno's chip, with 2 KB of memory.

**Arrays.** This is nimarray's kind, and the smallest group. The next sections are about it.

## One calculation, six ways

Take a table of 3 rows and 4 columns. Subtract from each row its mean, and add up the columns. It is short, and it needs what an array library is
for: a reduction along an axis, and broadcasting. In nimarray:
"""

nbCode:
  let a = reshape(arange(12, dtype = dtFloat32), @[3, 4])
  let left = a - mean(a, axis = 1, keepdims = true)
  echo sum(left, axis = 0)

nbText: &"""
The same in each library, built to be small, for an Arm Cortex-M4F (ulab and nimarray are measured on a Cortex-M7). Each program ran on an emulated board and gave the
same last number, 4.5.

**ulab**, in MicroPython, is NumPy's own spelling:

```python
{piece("ulab/on_a_board.py", "a = np.array", "print(\"sum")}```

**ndarray**, in Rust. `Array2<f32>` says that there are two axes of `f32`, and the compiler knows it:

```rust
{piece("rust_ndarray/src/main.rs", "let a: Array2", "let d =")}```

**Burn**, in Rust. The `2` is the number of axes. The type of the numbers and the device are values, as in nimarray:

```rust
{piece("rust_burn/src/main.rs", "let dev", "let d =")}```

**CMSIS-DSP**, in C. No broadcasting and no axis: the program walks the rows by itself, and the sum of the columns is written as a product with a row of ones.

```c
{piece("bare/with_cmsis_dsp.c", "for (int r", "arm_mat_mult")}```

The last is a **toy in Nim**, made for this post: an array whose type and shape are both in its Nim type. It runs here as well as on the board:
"""

nbCode:
  var t: Still[3, 4, float32]
  for i in 0 ..< 12: t.data[i] = float32(i)
  echo sumOfColumns(t.minus(meanOfRows(t))).data
  echo sizeof(t), " bytes"

nbText: """
48 bytes are the twelve numbers and nothing else. The shape is not stored anywhere, because the compiler wrote it into the loops.
"""

nbSvg(sizesPicture({
    "CMSIS-DSP, C": (size("dsp"), false), "The toy with fixed shapes, Nim": (size("still"), false),
    "ndarray, Rust": (size("ndarray"), false),
    "ulab, a few functions": (adds("few"), true), "ulab, everything, two axes": (adds("two_axes"), true),
    "ulab, everything, four axes": (adds("four_axes"), true), "Burn, Rust": (size("burn"), true),
    "nimarray, float32 alone": (oursFloat32, true), "nimarray": (ours, true)},
  {"Uno": 32256, "micro:bit 1": 256 * 1024, "micro:bit 2": 512 * 1024}),
  "How much code each one needs. Every program does the same calculation. The scale doubles: a step to the right is twice, not one more. The upright lines are all the room for code on three boards. " &
  "Purple squares: the library learns what to do with which dtype when the program runs. Blue squares: the compiler knows it. For ulab it is what the library adds to MicroPython, which takes " & kb(measured["firmware"]["alone"].getInt) & " KB by itself here.")

nbHowMade """
**1. The programs.** Each calculation is a small program in this post's data folder, shown whole at the end of the page. `measure.sh` builds them with the options for small code
(`-Os` for C, `opt-level = "s"` for Rust, `--opt:size` for Nim), runs them in QEMU, an emulator, and asks `size` for the bytes of code and constants. ulab cannot be measured alone, so
MicroPython is built without it and with it, and the picture shows the difference. nimarray's two numbers were measured by the step *nimarray on a Playdate*, with its own programs.

**2. The picture.** SVG, written as text when the page is built.
""" & codeOf("pictures.nim", "sizesPicture")

nbNote(&"""
These are not answers to one question. The larger libraries do much more, and a second calculation would cost them almost nothing. ulab and MicroPython also
bring a language to type in. And the numbers of ulab and nimarray are for another processor of the same family. Read the picture for its steps, not for its digits.
""", nkWarning, "What the picture does not say")

nbText: &"""
## Where the code goes

`a + b` is one loop. But in ulab `a` can be one of five types, and so can `b`, and nobody knows which until the line runs. ulab's manual counts it:

> requires 25 loops in C, because the `dtypes` of both `a`, and `b` can assume 5 different values, and the addition has to be resolved for all possible cases.

All the loops have to be in the device, including those that will never run. We can see it in Burn's program too. It contains the code to compare arrays, to take the absolute value, to
convert every type to every other, and our calculation asks for none of these.

In Rust's ndarray the type is part of the array's type. The compiler writes the loops for `f32` and no others. The whole program takes {kb(size("ndarray"))} KB, and
{kb(size("rust_alone"))} KB of them are there without any array.
"""

nbNote(&"""
nimarray is on the side of ulab and Burn: the dtype is a value, read when the program runs (decision [0011](../../decisions/#0011-the-element-type-of-an-array-is-a-value-its-dtype-not-a-part-of-its-type)). It has {dtypes} dtypes where ulab has five or
six. It does not write a loop for each *pair*: it first brings both arrays to one dtype, so `+` needs a loop per dtype, plus one shared set of conversions, from every dtype to every other.

Another step of the roadmap, *nimarray on a Playdate*, measured this same calculation while I was writing: {kb(ours)} KB, and {kb(oursFloat32)} KB in an experiment that leaves out every dtype but `float32`. (A Nim program
without nimarray is about 12 KB there.) What is left is the other half of the question: every *operation* of a family is there, because which one to do is also a value.
""", nkNim, "Where nimarray stands")

nbText: &"""
## How they get small: a list of what is needed

**ulab: switches.** A header file has {measured["ulab_switches"].getInt} switches that begin at 1, one for each function, operator and habit of an array. Set one to 0 and it is not compiled. I measured what is left:

| ulab with | Adds to MicroPython |
| --- | ---: |
| everything, four axes | {kb(adds("four_axes"))} KB |
| everything, two axes | {kb(adds("two_axes"))} KB |
| everything that makes sense with one axis | {kb(adds("one_axis"))} KB |
| two axes, `+ - * /`, `sum`, `mean`, `zeros`, `reshape`, no complex numbers | {kb(adds("few"))} KB |
| the Fourier transform alone | {kb(adds("one_function"))} KB |

The number of axes counts because ulab writes a loop inside a loop for each axis. nimarray walks any number of axes with one piece of code, so that row would not move for us.

**TensorFlow Lite Micro: a register.** The program names the operations its model uses, and the linker, the tool that puts the program together, leaves out the
others. [Its smallest example](https://github.com/tensorflow/tflite-micro/blob/main/tensorflow/lite/micro/examples/hello_world/hello_world_test.cc) names one:

```cpp
using HelloWorldOpResolver = tflite::MicroMutableOpResolver<1>;

TfLiteStatus RegisterOps(HelloWorldOpResolver& op_resolver) {{
  TF_LITE_ENSURE_STATUS(op_resolver.AddFullyConnected());
  return kTfLiteOk;
}}
```

**ExecuTorch: a list made by a tool.** ExecuTorch runs PyTorch's models. Its core is
[around 50 KB](https://github.com/pytorch/executorch/blob/main/docs/source/kernel-library-selective-build.md) without any operation. With all of its portable ones it
does not fit: a comment in [the script for Arduino](https://github.com/pytorch/executorch/blob/main/examples/arduino/build_arduino_library.sh) says that they cost "1.58 MB of text — twice the
Uno Q's 786 KB flash". So a tool reads the model and writes the list of operations, and an option,
`EXECUTORCH_ENABLE_DTYPE_SELECTIVE_BUILD`, cuts each operation down to the dtypes the model uses.

## How they save memory: a plan

Now the other memory, the one that holds the arrays. In ulab an array of 1000 `uint8` took {printed("1000 uint8")} on the emulated board, and the same in `float` took {printed("1000 float")}, out of
{printed("memory for Python in all")} for everything. A view of the first took {printed("a view of half of them")}. So a small dtype and views matter there, as ulab's manual advises, and the library asks
MicroPython for each array.

The network libraries do not ask. They know every step before the first one runs, so they know when each array is born and when it is needed
for the last time. Two arrays that never live at the same time can have the same place.

Here is a calculation of nine steps that finds the edges in a picture of 28 by 28 pixels: smooth it, take the differences across and down, square them, add, take the root, then
make it smaller and keep the largest of each row.
"""

nbCode:
  const pixels = 28 * 28
  let apart = oneAfterTheOther(@[
    Piece(name: "smooth", items: pixels, first: 1, last: 3),
    Piece(name: "across", items: pixels, first: 2, last: 4),
    Piece(name: "down", items: pixels, first: 3, last: 5),
    Piece(name: "across²", items: pixels, first: 4, last: 6),
    Piece(name: "down²", items: pixels, first: 5, last: 6),
    Piece(name: "sum", items: pixels, first: 6, last: 7),
    Piece(name: "edges", items: pixels, first: 7, last: 8),
    Piece(name: "smaller", items: 14 * 14, first: 8, last: 9),
    Piece(name: "largest", items: 14, first: 9, last: 9)])
  var shared = apart
  plan(shared)
  echo height(apart) * 4, " bytes, or ", height(shared) * 4, " with a plan"
  doAssert not overlaps(shared)

nbSvg(planPicture(apart, shared, 9, 4, 16 * 1024),
  "Nine arrays of float32. Time goes to the right, memory goes up: a rectangle is as wide as the life of an array and as tall as its size. Above, each array has a place of its own, and the calculation does not fit in the " &
  "first micro:bit (the purple line). Below, places are used again, and it does. The two smallest arrays are the thin strips on the right.")

nbHowMade """
**1. The plan** is the greedy one that TensorFlow Lite Micro describes in
[`greedy_memory_planner.h`](https://github.com/tensorflow/tflite-micro/blob/main/tensorflow/lite/micro/memory_planner/greedy_memory_planner.h), written again as a toy: take the arrays from the largest to the smallest, and put each in the first
gap left by those that live at the same time. The header says itself that this is not always the best plan, and that finding the best one is a hard problem.
""" & codeOf("planner.nim", "Piece", "plan") & """

**2. The picture** draws each piece from its first step to its last, at the place the plan gave it.
""" & codeOf("pictures.nim", "planPicture")

nbText: """
The same arithmetic in the same order, and the same answer. TensorFlow Lite Micro makes this plan in the device when it starts, inside one block of memory that the program hands over (it calls it the *arena*), and
asks for nothing afterwards. ExecuTorch makes it on the laptop, and the device only reads it.

## Whole numbers in place of floats

One more habit of the small devices. A trained network has many numbers and does not need many digits of each, so the libraries store a number in one byte: an `int8` *q* that
stands for `scale * (q - zero)`. It is called *quantization*. Here with nimarray, for some temperatures:
"""

nbCode:
  let celsius = asarray(@[-4.0, 0.0, 12.5, 21.3, 36.6])
  let scale = (36.6 + 4.0) / 255                 # the whole range in 255 steps
  let zero = round(-128 + 4.0 / scale)           # the byte that stands for 0 degrees
  let q = astype(round(celsius / scale) + zero, dtInt8)
  echo q
  echo round((astype(q, dtFloat64) - zero) * scale * 100) / 100

nbText: """
A quarter of the memory of `float32`, an error of at most half a step, and arithmetic that a chip without floats can do. It is the common currency of TensorFlow Lite Micro, CMSIS-NN and ExecuTorch on a microcontroller. Arm's
older library for signals has a cousin of it, *fixed point*: `q7`, `q15` and `q31` are whole numbers read as fractions between -1 and 1.

For an array library the lesson is where it lives. The scale belongs to the *meaning* of an array, and a sum of two such arrays needs three scales. It is not a dtype of the Array API standard, NumPy has none
either, and the few lines above show that it can be written on top.

"""

nbText: &"""
## What was checked and what was not

- **Built and run.** The four small programs, and six builds of MicroPython (one without ulab), by hand and then again with `measure.sh`, with the same bytes. The small programs ran in QEMU, and so did ulab, on
  an emulated Cortex-M3: the emulator's Cortex-M7 stopped at its first float.
- **Read in the source.** The switches of ulab, the planner and the register of TensorFlow Lite Micro, the documentation of ExecuTorch, the kernels of CMSIS-DSP, the README of TinyMaix, each at the commit in `sizes.json`.
- **Taken from their authors.** The sizes and times of TensorFlow Lite Micro (its paper of 2020), of ExecuTorch and of TinyMaix. I did not build these three.
- **Measured by another step.** nimarray's two sizes, and that its answer is 4.5 on the emulated Cortex-M7.
- **Not measured: speed.** An emulator counts instructions badly and time not at all. How fast any of this is needs a real board.
- **Not found.** An array library for microcontrollers in Nim. I searched the web once and read no package list, so it is not proof that there is none.
- **A guess.** That the dtype known late is the reason for most of Burn's size. The loops for types and operations we never use are in the program, and I did not separate what each reason costs.

## What this changes for nimarray

1. **Nothing in the interface.** A dtype and a backend that are values were chosen for the person who writes the program, and they stay. ulab shows that such an array is useful on a small device.
2. **The dtypes a program needs could be a list it gives when it is built,** as the backends already are (`-d:nimarrayBackends`, decision [0037](../../decisions/#0037-the-set-of-backends-is-closed-when-a-program-is-built-not-when-nimarray-is-written)). With `float32` alone the
   program loses {kb(ours - oursFloat32)} of its {kb(ours)} KB. A list of operations is the next step after that one, and ulab and ExecuTorch show that both are used.
3. **A backend for small devices would be small in what it answers.** A backend may say which capabilities it has, so one with two dtypes and few requests fits the interface as it is. Its loops could be Arm's, as TensorFlow
   Lite Micro does. That is the principle Pietro described today: ours are minimal, and the interface reaches the stronger ones.
4. **A backend that records can plan its memory.** The tape already knows which step reads which. When a real backend of that kind is built (phase 5), the plan above is a few dozen lines. The roadmap
   says so now.
5. **Quantized numbers stay out.** They are arithmetic on top of arrays, not a dtype.
6. **Which devices.** From the numbers here I would aim at boards like the second micro:bit, the Pico 2 and above, and not at the Uno, where a new nimarray array, a handful of pieces of memory before its first number, is already a large part of the 2 KB. The
   Playdate, with 16 MB, is a comfortable place to begin.

## Sources

Array libraries:

- [micropython-ulab](https://github.com/v923z/micropython-ulab), by Zoltán Vörös and contributors: the source, and the chapters
  [*Introduction*](https://github.com/v923z/micropython-ulab/blob/master/docs/manual/source/ulab-intro.rst) and [*Tricks*](https://github.com/v923z/micropython-ulab/blob/master/docs/manual/source/ulab-tricks.rst) of its manual.
- [ndarray](https://github.com/rust-ndarray/ndarray) and [nalgebra](https://github.com/dimforge/nalgebra), for Rust.
- [Burn](https://github.com/tracel-ai/burn), its CPU backend [burn-flex](https://github.com/tracel-ai/burn/blob/main/crates/burn-flex/README.md) and the chapter
  [*No Standard Library*](https://github.com/tracel-ai/burn/blob/main/burn-book/src/advanced/no-std.md) of its book.

Loops:

- Arm's [CMSIS-DSP](https://github.com/ARM-software/CMSIS-DSP) and [CMSIS-NN](https://github.com/ARM-software/CMSIS-NN).

Networks:

- Robert David and others, [*TensorFlow Lite Micro: Embedded Machine Learning on TinyML Systems*](https://arxiv.org/abs/2010.08678), 2020, and [its source](https://github.com/tensorflow/tflite-micro), with the page
  [*Memory Management*](https://github.com/tensorflow/tflite-micro/blob/main/docs/memory_management.md).
- [ExecuTorch](https://github.com/pytorch/executorch): [*Selective Build*](https://github.com/pytorch/executorch/blob/main/docs/source/kernel-library-selective-build.md) and
  [*Memory Planning*](https://github.com/pytorch/executorch/blob/main/docs/source/compiler-memory-planning.md).
- [TinyMaix](https://github.com/sipeed/TinyMaix), by Sipeed.
- Benoit Jacob and others, [*Quantization and Training of Neural Networks for Efficient Integer-Arithmetic-Only Inference*](https://arxiv.org/abs/1712.05877), 2017, for the scale and the zero.

The devices:

- The Uno, in [Arduino's list of boards](https://github.com/arduino/ArduinoCore-avr/blob/master/boards.txt). The first micro:bit, in
  [MicroPython's memory map](https://github.com/micropython/micropython/blob/master/ports/nrf/boards/nrf51x22_256k_16k.ld), and the second, in [its own](https://github.com/lancaster-university/codal-microbit-v2/blob/master/ld/nrf52833-softdevice.ld).
- The Pico 2, in [ExecuTorch's tutorial](https://github.com/pytorch/executorch/blob/main/docs/source/pico2_tutorial.md). The Playdate, on [Wikipedia](https://en.wikipedia.org/wiki/Playdate_(console)).

In this devlog: [An open set of backends](../an-open-set-of-backends/), [How other languages do arrays](../how-other-languages-do-arrays/).
"""

nbSave
