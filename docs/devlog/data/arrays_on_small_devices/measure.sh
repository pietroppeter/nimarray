#!/bin/sh
# How the sizes of the post were measured: the same calculation in each library, built for a small
# Arm processor, and the bytes of code and constants in the program (`text` of `size`).
# From the root of the repository: sh docs/devlog/data/arrays_on_small_devices/measure.sh WORK
# It needs Ubuntu's gcc-arm-none-eabi and qemu-system-arm, rustup with the target
# thumbv7em-none-eabihf, and WORK/ with checkouts of CMSIS-DSP, CMSIS_6, micropython (with its
# submodules lib/lwip and lib/micropython-lib) and micropython-ulab. CI does not run it.
# The commits and the answers are in sizes.json.
set -e
here=$(cd "$(dirname "$0")" && pwd); work=$(cd "$1" && pwd); out=$work/out; mkdir -p "$out"
cpu="-mcpu=cortex-m4 -mthumb -mfloat-abi=hard -mfpu=fpv4-sp-d16"
link="-nostartfiles -T$here/bare/board.ld -Wl,--gc-sections -specs=nano.specs -specs=nosys.specs"
answer() {  # name, program: its size, and the number it prints on the emulated board
  echo "$1: $(arm-none-eabi-size "$2" | tail -1 | awk '{print $1}') bytes, prints $(timeout 20 qemu-system-arm \
    -M mps2-an386 -cpu cortex-m4 -nographic -semihosting -kernel "$2" 2>&1)"
}

# CMSIS-DSP
dsp=$work/CMSIS-DSP
arm-none-eabi-gcc $cpu -Os -ffunction-sections -fdata-sections -I"$dsp/Include" -I"$dsp/PrivateInclude" \
  -I"$work/CMSIS_6/CMSIS/Core/Include" "$here/bare/with_cmsis_dsp.c" "$here/bare/start.c" \
  "$dsp/Source/StatisticsFunctions/arm_mean_f32.c" "$dsp/Source/BasicMathFunctions/arm_offset_f32.c" \
  "$dsp/Source/MatrixFunctions/arm_mat_mult_f32.c" $link -o "$out/dsp.elf" 2>/dev/null
answer "CMSIS-DSP" "$out/dsp.elf"

# the toy in Nim
nim c --hints:off --cpu:arm --os:any --mm:arc -d:useMalloc -d:danger --opt:size --panics:on \
  --threads:off -d:noSignalHandler --nimcache:"$out/nimcache" \
  --arm.any.gcc.exe:arm-none-eabi-gcc --arm.any.gcc.linkerexe:arm-none-eabi-gcc \
  --passC:"$cpu -ffunction-sections -fdata-sections -I$here/bare" \
  --passL:"$cpu $here/bare/start.c $link" -o:"$out/still.elf" "$here/bare/board.nim" >/dev/null 2>&1
answer "still.nim" "$out/still.elf"

# Rust: the program without arrays, then with
export RUSTFLAGS="-C link-arg=-Tlink.x" CARGO_BUILD_TARGET=thumbv7em-none-eabihf
for name in ndarray burn; do
  cp -r "$here/rust_$name" "$out/"; cd "$out/rust_$name"
  for features in "" "--features arr"; do
    cargo build -q --release $features 2>/dev/null
    answer "Rust, $name, '$features'" target/$CARGO_BUILD_TARGET/release/nd
  done
done

# ulab, as part of MicroPython for an emulated Cortex-M7: the size of the whole firmware
firmware() {  # name, then what ulab is told
  name=$1; shift; module=; [ -n "$1" ] && module="USER_C_MODULES=$work/micropython-ulab/code"
  make -s -C "$work/micropython/ports/qemu" -j4 BOARD=MPS2_AN500 BUILD="$out/$name" MICROPY_USE_COMPILER_PLUGIN=none \
    MICROPY_FLOAT_IMPL=float SUPPORTS_HARDWARE_FP_DOUBLE=0 $module CFLAGS_EXTRA="-Wno-error $*" >"$out/$name.log" 2>&1
  echo "MicroPython, $name: $(arm-none-eabi-size "$out/$name/firmware.elf" | tail -1 | awk '{print $1}') bytes"
}
make -s -C "$work/micropython/mpy-cross" >/dev/null 2>&1
firmware alone
firmware one-axis -DULAB_MAX_DIMS=1
firmware two-axes -DULAB_MAX_DIMS=2
firmware four-axes -DULAB_MAX_DIMS=4
firmware few "-DULAB_CONFIG_FILE=\\\"$here/ulab/few.h\\\""
firmware one-function "-DULAB_CONFIG_FILE=\\\"$here/ulab/one_function.h\\\""
