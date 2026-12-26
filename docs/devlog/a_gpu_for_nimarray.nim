## devlog: 26 Dec 2026 04:35 research.20 | A GPU for nimarray | What a GPU is, why a Mac has one, where people get the big ones and what they cost. Then our first sums on a GPU, from Nim.
## kind: research
import std/[json, math, os, strformat, strutils]
import nimib
import ../blocks
import data/a_gpu_for_nimarray/pictures

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "a_gpu_for_nimarray"
let
  apple = parseFile(here / "apple_runner.json")
  linux = parseFile(here / "linux_runner.json")
  mlx = parseFile(here / "apple_runner_mlx.json")
  mac = parseFile(here / "mac.json")
  macMlx = parseFile(here / "mac_mlx.json")
  prices = parseFile(here / "prices.json")

proc at(run: JsonNode; name: string; items: int): JsonNode =
  for r in run["rows"]:
    if r["name"].getStr == name and r["items"].getInt == items: return r
  doAssert false, name
proc num(x: float): string =
  if x >= 9.95: insertSep($int(round(x)), ',')
  elif x >= 0.995: formatFloat(x, ffDecimal, 1)
  elif x >= 0.00995: formatFloat(x, ffDecimal, 2)
  else: formatFloat(x, ffDecimal, 4)
proc f(n: JsonNode; key: string): float = n[key].getFloat
proc times(n: JsonNode; slow, fast: string): string = num(n.f(slow) / n.f(fast))
proc price(who, key: string): float =
  for r in prices["rows"]:
    if r["who"].getStr == who: return r.f(key)
proc money(x: float): string = "$" & formatFloat(x, ffDecimal, 2)

let
  exp10M = apple.at("exp(a) * sin(b)", 10_000_000)
  each = apple.f("hundred_waiting_each")
  once = apple.f("hundred_waiting_once")
  macAdd = mac.at("a + b", 10_000_000)
  macExp = mac.at("exp(a) * sin(b)", 10_000_000)
  macMat = mac.at("a . b (square)", 2048)
  macMlxAdd = macMlx.at("a + b", 10_000_000)
  macMlxExp = macMlx.at("exp(a) * sin(b)", 10_000_000)
  macMlxMat = macMlx.at("a @ b (square)", 2048)
  macMlxFit = macMlx.at("X.T @ g", 1_000_000)
  macMlxFit2 = macMlx.at("X @ w", 1_000_000)
  macEach = mac.f("hundred_waiting_each")
  macOnce = mac.f("hundred_waiting_once")
  t4 = price("Modal", "small_price")
  freeHours = int(prices.f("modal_free_credits") / t4 / 5) * 5

let
  counts = parseFile(here / "counts.json")
  cases = counts["cases"].getInt
  fits32 = counts["fit_webgpu"].getInt

nbText: &"""
The post [What a backend brings](../what-a-backend-brings/) found that other arrays make scikit-learn much faster only on a GPU, and asked if the next backend should aim at one. Pietro answered that it might make sense, and asked what comes first: does a Mac have a GPU? How do people benchmark on one, do they buy machines or rent them? Is Modal a reasonable choice?

## What we found

- **Every Mac with an Apple chip has a GPU.** It is on the same chip as the processor, and it can run array programs. It cannot run CUDA, NVIDIA's system, which most of the published numbers are about.
- **People do all of it: buy, rent, borrow.** Projects with many users keep machines of their own or have them lent. Smaller ones rent by the minute, only when a pull request asks. Single people use a free notebook.
- **Modal is a good choice for us.** It bills by the second, its small GPU costs {money(t4)} an hour, and its free plan has ${prices["modal_free_credits"].getInt} of credits each month, about {freeHours} hours of that GPU.
- **We can start with no money at all.** GitHub's free Mac runners have an Apple GPU that programs can use. Nim ran there, on the GPU, and its answers agree with nimarray's.
- **A GPU is slow to start and fast once it runs.** On Pietro's Mac, `exp(a) * sin(b)` on ten million numbers was more than ten times faster on the GPU than with nimarray on the processor. Adding ten numbers took more than a thousand times longer.
- **Most GPUs that people own do not like `float64`.** Apple's has none. That matters more to nimarray than any price: our numbers are `float64` unless you say otherwise.

## What a GPU is

A processor has a few cores, about ten in a laptop, and each is built to finish one list of instructions as soon as possible. Much of the chip is there to avoid waiting: memory close by, guesses about what comes next.

A GPU makes the other choice. It has thousands of small workers, each slower than a core, and uses the space for arithmetic. NVIDIA's guide puts it this way: a processor runs a few tens of threads as fast as it can, and a GPU [runs thousands at once](https://docs.nvidia.com/cuda/cuda-programming-guide/01-introduction/introduction.html), each slower, for a larger total.

It was made for pictures, where every pixel needs the same small computation. An array operation has the same shape: `a + b` is one addition, repeated for every item, and no item waits for another.

The small program that every worker runs is called a **kernel**. This is the whole kernel of `a + b`:
"""

nbText: """
```rust
@group(0) @binding(0) var<storage, read> a: array<f32>;
@group(0) @binding(1) var<storage, read> b: array<f32>;
@group(0) @binding(2) var<storage, read_write> c: array<f32>;

@compute @workgroup_size(256)
fn main(@builtin(global_invocation_id) id: vec3u) {
  c[id.x] = a[id.x] + b[id.x];
}
```

It has no loop. It says what worker number `id.x` does, and the GPU starts as many as there are items. The language is WGSL, the one of WebGPU, which looks like Rust.

People who make pictures call the same thing a **shader**. A shader for a picture is a function that receives the position of one pixel and returns its colour, and the GPU calls it for all the pixels. The kernel above receives a position in an array, and writes a number. The idea is one: write what happens at one place, and let the GPU do every place.

The rest of the work belongs to the program on the processor. It copies the numbers to the GPU, puts the kernel in a queue, waits, and copies the answer back.
"""

nbMermaid("""
sequenceDiagram
  participant P as Processor
  participant G as GPU
  P->>G: copy a and b
  P->>G: run the kernel
  Note over P: free to do other work
  P->>G: is it done?
  G-->>P: yes
  G-->>P: copy c back
""", "**One operation on a GPU.** Three of the five messages are not arithmetic: the copies and the wait. They decide whether a GPU is worth it.")

nbText: """
Two kinds of machine differ in the copies. A **separate card** has its own memory, and everything goes through a cable. In a **Mac** the processor and the GPU share one memory, so a program that is careful can skip the copy.

## Which GPU, and which language

Each maker has its own way in, and a few ways work for all.

| GPU | where you meet it | its own language | `float64` |
|---|---|---|---|
| Apple | every Mac with an Apple chip | Metal | none |
| NVIDIA GeForce | gaming PCs, cheap rentals | CUDA | yes, at 1/64 of the `float32` speed |
| NVIDIA A100 | rentals, research centres | CUDA | yes, at 1/2 |
| AMD | gaming PCs, some supercomputers | HIP | depends on the model |
| Intel | many laptops | SYCL | depends on the model |

**WebGPU** is the way that works for all of them. It was made for browsers, and there are libraries that give it to any program: [wgpu-native](https://github.com/gfx-rs/wgpu-native) runs the same kernel through Metal on a Mac, Vulkan on Linux and DirectX 12 on Windows. The price is that it offers only what all of them have. Its numbers are `float32`, a half precision `float16` where the GPU has it, and integers of 32 bits. It has no type of 64 bits at all.

"""
nbNote("""
**Pietro's Mac has an M3 Pro**, with 11 processor cores and 14 GPU cores. An Apple core is not a processor's core: each holds many of the small workers. So the machine is fine for learning, for writing the backend and for timing it. What it cannot tell us is how fast a CUDA backend is.
""", nkInfo, "The Mac on the desk")

nbText: &"""
## Our first sums on a GPU

We wrote about 200 lines of Nim over wgpu-native, and ran the same program on three machines: Pietro's Mac, and two that GitHub gives for free to public repositories. Everything is in `float32`, and every answer was compared with nimarray's.

- **Pietro's Mac**, a laptop with an M3 Pro.
- **GitHub's Mac**, a virtual one with 3 cores of an M1. It shows a real GPU to its programs, "{apple["gpu"].getStr}".
- **GitHub's Linux machine, with no GPU.** There Mesa, the open source drivers, [plays the part of one](https://docs.mesa3d.org/drivers/llvmpipe.html) on the processor.
"""

nbSvg(curves(mac, ["a + b", "exp(a) * sin(b)"]), "**Pietro's Mac: time of one operation, with the numbers already on the GPU.** Both axes are logarithmic, from 10 items to 10 million. The GPU's line is flat for a long time, because what it pays is the start. For the exponential and the sine it wins from about a million items. For the addition it never does.")

nbText: &"""
Three things to read there.

**A call costs about a millisecond**, whatever the size. For an array of ten numbers that is everything. Apple's own library pays much less, as we see below, so most of it is not the GPU's fault.

**The kind of work decides.** An addition is so cheap that the time goes to moving numbers through memory, and in a Mac both sides use the same memory. At ten million items the GPU took {num(macAdd.f("gpu"))} ms and the processor {num(macAdd.f("nimarray"))}. An exponential and a sine are real arithmetic: {num(macExp.f("gpu"))} ms against {num(macExp.f("nimarray"))}.

**Copies can eat the gain.** With the numbers sent and the answer brought back every time, the {num(macExp.f("gpu"))} ms become {num(macExp.f("gpu_with_copies"))}. Our program does not use the memory that a Mac shares, and a better one could.

GitHub's Mac tells the same story with other numbers. The same operation took {num(exp10M.f("gpu"))} ms on the GPU and {num(exp10M.f("nimarray"))} on the processor.

### Waiting is what hurts

We also did a hundred small additions, each on the answer of the one before. When the program waited for the GPU after every addition, they took {num(macEach)} ms on Pietro's Mac. When it sent all hundred and waited once, they took {num(macOnce)}, which is {num(macEach / macOnce)} times less. On GitHub's Mac it was {num(each)} ms against {num(once)}.
"""

nbNote("""
nimarray's `tape` backend already works this way: it writes down each operation, and computes only when somebody reads the numbers. It was built as a toy, to prove that the interface does not assume that an operation is over when the function returns. A GPU backend would need exactly that.
""", nkNim, "We have the right shape already")

nbText: &"""
### How fast it can be when it is done well

Our kernels are the simplest ones that work. To see what a GPU gives in expert hands, we ran [MLX](https://github.com/ml-explore/mlx), Apple's own array library, on the same Macs. This is Pietro's, in milliseconds, with GitHub's Linux processor in the first row. The first two columns are for ten million items, the last for two square tables of side 2,048.

| | `a + b` | `exp(a) * sin(b)` | product |
|---|---|---|---|
| Linux, nimarray | {num(linux.at("a + b", 10_000_000).f("nimarray"))} | {num(linux.at("exp(a) * sin(b)", 10_000_000).f("nimarray"))} | {num(linux.at("a . b (square)", 2048).f("nimarray"))} |
| Mac, nimarray | {num(macAdd.f("nimarray"))} | {num(macExp.f("nimarray"))} | {num(macMat.f("nimarray"))} |
| Mac, NumPy | {num(macMlxAdd.f("numpy"))} | {num(macMlxExp.f("numpy"))} | {num(macMlxMat.f("numpy"))} |
| Mac's GPU, our kernels | {num(macAdd.f("gpu"))} | {num(macExp.f("gpu"))} | {num(macMat.f("gpu"))} |
| Mac's GPU, MLX | {num(macMlxAdd.f("mlx"))} | {num(macMlxExp.f("mlx"))} | {num(macMlxMat.f("mlx"))} |

- **Item by item, our simple kernels are as good as MLX's** on large arrays, give or take the noise.
- **For the product of two tables they are not.** Ours is {num(macMat.f("nimarray") / macMat.f("gpu"))} times faster than nimarray on the processor, and still {num(macMat.f("gpu") / macMlxMat.f("numpy"))} times slower than NumPy with no GPU at all, which hands the product to Apple's own library. MLX is {times(macMlxMat, "numpy", "mlx")} times faster than NumPy.
- **MLX starts sooner.** Its addition of ten numbers takes {num(macMlx.at("a + b", 10).f("mlx"))} ms, and ours {num(mac.at("a + b", 10).f("gpu"))}. So most of the millisecond is probably in how our program waits for an answer through wgpu-native. We have not looked into it yet.

And the two products inside a logistic regression, on a million rows of 20 columns:

| | NumPy | MLX on the GPU | |
|---|---|---|---|
| `X @ w` | {num(macMlxFit2.f("numpy"))} | {num(macMlxFit2.f("mlx"))} | {times(macMlxFit2, "numpy", "mlx")} times faster |
| `X.T @ g` | {num(macMlxFit.f("numpy"))} | {num(macMlxFit.f("mlx"))} | {times(macMlxFit, "mlx", "numpy")} times slower |

**Together they take about the same time**, so a fit on a table with few columns would gain little from this GPU. On GitHub's smaller Mac both were slower on the GPU. The gains that scikit-learn publishes come from larger tables and larger GPUs.
"""

nbText: &"""
## The question of `float64`

Python's numbers and NumPy's are `float64` by default, and so are nimarray's. GPUs come from games, where `float32` is plenty.

- **Metal has no `double` at all.** MLX refuses a `float64` array on the GPU, and we saw it: `{mlx["float64"].getStr.replace("float64 on the GPU: ", "")}`. PyTorch does the same on a Mac.
- **WebGPU has none**, on any GPU.
- **NVIDIA's cards for games have it, on paper.** They do 64 times fewer operations each second than in `float32`. The ones for data centres do half as many as in `float32`.

The [Array API standard](https://data-apis.org/array-api/latest/API_specification/data_types.html) allows for this. A device may lack some dtypes, and its default float may be `float32`: a program is meant to ask, with `dtypes(device=...)`.

It changes our tests too. Of the {insertSep($cases, ',')} cases where we compare nimarray with NumPy, {insertSep($fits32, ',')} use nothing that WebGPU lacks. The others need a type of 64 bits, a small integer or a complex number. The backend would answer that it does not have them, which our interface already allows, and `float32` cases would have to be added for what is left thin.

And answers will not be the same bits. A GPU has its own `exp`. Ours were within {formatFloat(mac.at("exp(a) * sin(b)", 1000).f("farthest") * 1e7, ffDecimal, 1)} parts in ten million, a few units in the last place of a `float32`.

## How others get their machines

We read how projects with GPU code test it and time it, from their own repositories.

| project | what it uses | how it gets it |
|---|---|---|
| [scikit-learn](https://blog.scientific-python.org/scikit-learn/gpu-ci/) | one NVIDIA T4 | rents GitHub's GPU runner, only for pull requests with a label, with a limit of $50 a month |
| [Burn](https://github.com/tracel-ai/burn/tree/main/.github/workflows) (Rust) | NVIDIA cards, and Macs | rents, a machine started for each job |
| [SciPy](https://github.com/scipy/scipy/tree/main/.github/workflows) | an NVIDIA machine | a machine kept for it, on premises by its name |
| [tinygrad](https://github.com/tinygrad/tinygrad/tree/master/.github/workflows) | NVIDIA, AMD and Macs | its own machines |
| [MLX](https://github.com/ml-explore/mlx/tree/main/.github/workflows) | Macs | its own machines |
| [JuliaGPU](https://github.com/JuliaGPU/buildkite) | all four makers | a pool of machines shared by the Julia projects |
| [CuPy](https://github.com/cupy/cupy/tree/main/.pfnci) | many NVIDIA setups | a test service of the company behind it |

Three habits are worth copying.

- **A GPU test is asked for, not run every time.** scikit-learn's label keeps the bill small.
- **A published timing names the GPU.** Ten times faster than what, and on which card, is most of the information.
- **A timing must wait, and must warm up.** The call returns before the GPU is done, so a careless stopwatch measures only the time to ask. The first run also includes the compilation of the kernel. [CuPy](https://docs.cupy.dev/en/stable/user_guide/performance.html) and [JAX](https://docs.jax.dev/en/latest/benchmarking.html) both explain it.

A shared machine can also go away: Quansight's open GPU server, which built packages for conda-forge, [was closed](https://github.com/Quansight/open-gpu-server) in March 2026.

## NVIDIA's names, a primer

The cards one can rent are nearly all NVIDIA's, and their names look like random letters. They make sense once you know that three things are being named: the **generation**, the **family**, and the **size**.

**The generation is a scientist.** Every two years or so NVIDIA designs a new kind of chip and names it after a person. The name often shrinks to a letter in front of a number.

| generation | from | for games | for workstations | for data centres |
|---|---|---|---|---|
| **Turing**, after Alan Turing | 2018 | RTX 20.. | Quadro RTX .. | T4 |
| **Ampere**, after André-Marie Ampère | 2020 | RTX 30.. | RTX A.. | A10, A100 |
| **Ada**, after Ada Lovelace | 2022 | RTX 40.. | RTX .. Ada | L4, L40 |
| **Hopper**, after Grace Hopper | 2022 | | | H100, H200 |
| **Blackwell**, after David Blackwell | 2024 | RTX 50.. | RTX PRO .. Blackwell | B200, B300 |
| **Rubin**, after Vera Rubin | 2026 | | | inside Vera Rubin machines |

**The family says who it is for**, and it is the columns of that table.

- **GeForce** is for games. It is the cheapest for its speed in `float32`. In `RTX 4090` the 40 is the generation and the 90 the size: 60 is a common card, 90 the largest. `Ti` and `SUPER` mean a bit more than the same number without them.
- **Workstation** cards are for people who draw, design and simulate. They are close relatives of the GeForce ones, usually with more memory. They were called **Quadro** until 2020.
- **Data centre** cards have no name but a letter and a number. They were called **Tesla** until 2020, and old pages still say so. The large ones, with 100 or 200 in the name, are the only ones here that are good at `float64`.

**The size** compares only inside one family and one generation. The T4 and the L4 share a 4, and the L4 is almost four times faster in `float32`, because it is two generations younger.

### The same names, read again

These are cards of our price table, with what NVIDIA's own pages say of them. The speed is in teraflops, millions of millions of operations each second.

| card | what the name says | memory | `float32` | `float64` |
|---|---|---|---|---|
| T4 | Turing, small | 16 GB | 8.1 | not given |
| L4 | Ada, small | 24 GB | 30.3 | not given |
| A10 | Ampere, middle | 24 GB | 31.2 | not given |
| A100 | Ampere, large | 80 GB | 19.5 | 9.7 |
| H100 | Hopper, large | 80 GB | 67 | 34 |

Look at the A10 and the A100. In plain `float32` the smaller one is faster on paper, and it costs less than half at Modal. What the A100 has more of is memory, the speed of that memory, `float64`, and units that multiply matrices.
"""

nbNote("""
- **Four cards are called something like RTX 5000**, and they are of four generations: Quadro RTX 5000 (Turing), RTX A5000 (Ampere), RTX 5000 Ada, and RTX PRO 5000 Blackwell. The GeForce RTX 5090 is a fifth thing, a card for games.
- **A10 and RTX A5000 share the A**, because both are Ampere, but one is for data centres and the other for a desk.
- **A10G** is the variant of the A10 in [Amazon's G5 machines](https://aws.amazon.com/ec2/instance-types/g5/).
- **GB200 is not a bigger B200.** It is one board with a processor, called Grace, and two Blackwell GPUs. The G is for Grace.
- **DGX** is a whole computer sold by NVIDIA, with several GPUs in it. **NVL72** is a cabinet with 72 of them.
- **SXM and PCIe** are two shapes of the same card. PCIe goes in a normal slot. SXM is made for servers, with more power, and is a bit faster.
""", nkWarning, "Names that trip people up")

nbText: &"""
**What is inside.** A page about a card counts three kinds of units.

- **CUDA cores** are the small workers of this article. They run any kernel, and the `float32` column is about them.
- **Tensor cores** only multiply small matrices, very fast, mostly in low precision. Neural networks live on them.
- **RT cores** follow rays of light, for pictures. An array library has no use for them.

This is why the largest number on a page can mislead. NVIDIA's page for the H100 goes up to 3,958 teraflops, for matrices in numbers of 8 bits. For our kernels the number to read is 67.

**CUDA** itself is not a card. It is NVIDIA's way to program all of them, and the same program runs on a GeForce and on an H100. What a chip can do is its **compute capability**, a version number that grows with the generation: 7.5 for Turing, 9.0 for Hopper. A library that says it needs 8.0 or more means Ampere or later, and leaves the T4 out.

**For nimarray**, a T4 is enough to know that the answers are right. For a timing worth publishing, one card people own (a GeForce) and one large card (an A100 or an H100) say more than five in the middle.

## Where to get one, and for how much

These are prices for an hour, from each seller's page on 26 December 2026.
"""

block:
  proc cell(r: JsonNode; key: string): string =
    if r[key].getStr.len == 0: "" else: money(r.f(key & "_price")) & " " & r[key].getStr
  var table = "| | cheapest | middle | large |\n|---|---|---|---|\n"
  for r in prices["rows"]:
    let (who, link) = (r["who"].getStr, r["link"].getStr)
    table.add "| [" & who & "](" & link & ") | " & r.cell("small") & " | " & r.cell("middle") & " | " & r.cell("large") & " |\n"
  nbText: table

nbText: &"""
What the names mean is [just above](#nvidia-s-names-a-primer). For testing that answers are right, any of them will do.

**Free.**

- **GitHub's Mac runners**, for public repositories. This is what we used.
- **[Google Colab](https://research.google.com/colaboratory/faq.html)**, a notebook in the browser with an NVIDIA GPU. It promises neither the GPU nor how long you keep it, and a session lasts at most 12 hours.
- **Kaggle**, a notebook too, with a weekly allowance of about 30 hours by what others write. We could not check that on its own page.

**Rent by the second: [Modal](https://modal.com/pricing).** You write a Python function, mark it with the GPU it needs, and it runs on their machine and stops. Nothing is left on by mistake, which is the classic way to get a surprising bill. The processor and the memory are billed apart, and add about ten cents an hour to a small job.

**Rent a machine by the hour: Runpod, Thunder Compute, Lightning, or OVHcloud in Europe.** You get a computer to log in to. That is better for a long session of trial and error, and you have to remember to turn it off. [Vast.ai](https://vast.ai/pricing) is a market where people rent out their own machines: often the cheapest, with prices that move.

**The large clouds** (Amazon, Google, Microsoft) have everything. By Thunder Compute's comparison, which is a seller's, they cost two to four times as much for an H100.

**Buy.** A GeForce RTX 5060 Ti with 16 GB was [launched at $429](https://www.tomshardware.com/pc-components/gpus/nvidia-geforce-rtx-5060-ti-16gb-review) in 2025, without the computer around it. At Modal's price for a T4 that is about {int(429 / t4 / 10) * 10} hours. Buying makes sense for somebody who uses it every day.
"""

nbNote(&"""
1. **Learn and build on the Mac**, which has a GPU already.
2. **Test on GitHub's free runners** at each pull request: correct answers on Linux with no GPU, and on an Apple GPU.
3. **Time on NVIDIA with Modal**, a few minutes at a time, when there is something to publish. Ten runs of six minutes on a T4 cost about {money(t4)}, inside the free credits.
4. **Buy nothing** for now.
""", nkDone, "What we would do")

nbText: """
## What Nim has

- **[Tattletale](https://github.com/mratsim/tattletale)** by Mamy Ratsimbazafy, who wrote Arraymancer, is new and the most relevant. You write a kernel in a subset of Nim, and a macro turns it into CUDA, Metal, WebGPU, OpenCL and others when the program is compiled. Its notes report a matrix product as fast as MLX's on an M4 Max. We read it and did not run it.
- **[Shady](https://github.com/treeform/shady)** by treeform turns Nim into the languages of graphics, compute shaders included.
- **[Arraymancer](https://github.com/mratsim/Arraymancer)** has tensors on CUDA and on OpenCL. We already have a backend of its processor tensors.
- **MLX has [an interface in C](https://github.com/ml-explore/mlx-c)**, so Nim can call it, as it calls any C library.

So a Nim program could have its kernels in Nim, checked by the same compiler. That is a question for later. A first backend needs a handful of short kernels, which can be written as text.

## Which GPU backend first

| | WebGPU | MLX | CUDA |
|---|---|---|---|
| runs on | nearly every GPU | Apple's | NVIDIA's |
| `float64` | no | not on the GPU | yes |
| who writes the kernels | we do | Apple did | we do, or call NVIDIA's libraries |
| fast matrix product | a lot of work | yes, from day one | yes, from NVIDIA's library |
| testing each pull request | free | free | about a cent a minute |
| in a browser | the same kernels | no | no |

**We propose WebGPU.** It is the only one that runs on the Mac, on the machines that test us and on a rented card, so nobody needs special hardware to use it or to check it. Writing the kernels ourselves is slower and teaches more, and learning is half of why we are here. If what we want is speed on a Mac, with little of our own, MLX is the better answer.

Two warnings. A browser does not let a program stop and wait for the GPU: reading the numbers back is always a promise for later, and `values(a)` in nimarray answers at once. The kernels would carry over to a web page, and the code around them would not. And a fast matrix product is hard: ours is naive, and on the Linux machine that plays a GPU it was far slower than nimarray's own.

### What the first step would be

Small, so that it can fail cheaply. The operations item by item, sums, and a plain matrix product, in `float32`, written down first and run together when somebody reads the answer. It is done when our tests pass on it for what it says it has, on GitHub's two free runners, and when a post shows from which size it wins.
"""

nbNote("""
**Should the first GPU backend be WebGPU, for reach and for learning, or MLX, for speed on a Mac?** We recommend WebGPU. The plan that opens the phase will take the answer from here, and nothing is built before it.

**Pietro's answer**, 26 December 2026: WebGPU. The step *A first backend on a GPU* of the [roadmap](../../roadmap/) carries it out.
""", nkQuestion, "For Pietro")

nbText: &"""
## What this changes for nimarray

- **A new step in phase 5**, *A first backend on a GPU*, after the phase's plan.
- **The default float may depend on the backend.** Today it is `float64` everywhere, and an array made with no dtype would fail on a GPU without one. The step has to settle this, and it is a choice about what a user types.
- **The tests need more in `float32`.** {insertSep($fits32, ',')} cases of {insertSep($cases, ',')} could run on WebGPU today.
- **The benchmark page would name the GPU**, beside the machine, and would time from three starting points: numbers already there, numbers copied each time, and many operations with one wait.
- **`oneLoop()` has a cousin here.** Joining `a + b * c` into one loop saves memory traffic on a processor. On a GPU it also saves the start of a kernel, and the wait between two of them.

## Sources

- What a GPU is: NVIDIA, [CUDA Programming Guide](https://docs.nvidia.com/cuda/cuda-programming-guide/01-introduction/introduction.html), introduction. The speed of NVIDIA's cards in `float64`: Wikipedia's tables of [Ampere](https://en.wikipedia.org/wiki/Ampere_%28microarchitecture%29) and [Ada Lovelace](https://en.wikipedia.org/wiki/Ada_Lovelace_%28microarchitecture%29).
- NVIDIA's names: its table of [every card and its compute capability](https://developer.nvidia.com/cuda/gpus), which groups them by generation, and the pages of the [T4](https://www.nvidia.com/en-us/data-center/tesla-t4/), [L4](https://www.nvidia.com/en-us/data-center/l4/), [A10](https://www.nvidia.com/en-us/data-center/products/a10-gpu/), [A100](https://www.nvidia.com/en-us/data-center/a100/), [H100](https://www.nvidia.com/en-us/data-center/h100/) (the numbers are of the SXM one) and [GB200](https://www.nvidia.com/en-us/data-center/gb200-nvl72/). The years, the people and the end of the old names: Wikipedia on the generations, on [Tesla](https://en.wikipedia.org/wiki/Nvidia_Tesla) and on [Quadro](https://en.wikipedia.org/wiki/Quadro).
- Apple: the [Metal Shading Language Specification](https://developer.apple.com/metal/Metal-Shading-Language-Specification.pdf), section 2.1; Wikipedia on the [M3](https://en.wikipedia.org/wiki/Apple_M3); MLX on [its data types](https://ml-explore.github.io/mlx/build/html/python/data_types.html); PyTorch on [MPS](https://docs.pytorch.org/docs/stable/notes/mps.html).
- WebGPU: the [WGSL specification](https://www.w3.org/TR/WGSL/); wgpu-native 29.0.1.1.
- Tim Head, [scikit-learn's GPU tests](https://blog.scientific-python.org/scikit-learn/gpu-ci/), August 2024. The other projects: their workflow files, read in December 2026. Who owns SciPy's machine is not written there.
- GitHub: [the runners](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) and [their prices](https://docs.github.com/en/billing/reference/actions-runner-pricing). The GPU runner needs a paid plan.
- Prices: the sellers' pages. We did not rent anything, so what we say of Modal comes from its documentation and price list.
- Our times: the best of several runs, once, on Pietro's laptop ({mac["machine"].getStr}, 14 GPU cores, macOS 15.7.3), with other programs open, and on GitHub's shared machines ({apple["machine"].getStr}; {linux["machine"].getStr}). Read the ratios. On the laptop a second run gave nearly the same times above a millisecond, with one large exception: `exp(a) * sin(b)` at ten million on the GPU took twice as long, 3.0 ms.
"""

nbSave
