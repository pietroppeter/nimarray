# Builds a Nim program for a Cortex-M7, the processor of a Playdate, with gcc-arm-none-eabi and Nim 2.4.
#   build.sh SRC PROGRAM OUT [options of nim]     SRC is nimarray's src folder
# Alone, the program is only measured. With BOARD=board.ld it is built for QEMU's board mps2-an500 and can run:
#   qemu-system-arm -M mps2-an500 -nographic -monitor none -serial none -semihosting-config enable=on,target=native -icount shift=0 -kernel OUT
here="$(cd "$(dirname "$0")" && pwd)"; src="$1"; program="$2"; out="$3"; shift 3
chip="-mthumb -mcpu=cortex-m7 -mfloat-abi=hard -mfpu=fpv5-sp-d16"
link="--specs=nosys.specs"
if [ -n "$BOARD" ]; then
  arm-none-eabi-gcc $chip -O2 -c "$here/start.c" -o "$out.start.o" || exit 1
  link="--specs=rdimon.specs -nostartfiles -T$here/$BOARD $out.start.o -Wl,--wrap=malloc,--wrap=free,--wrap=realloc,--wrap=calloc"
fi
nim c --skipParentCfg --skipProjCfg --noNimblePath --hints:off --warnings:off "--path:$src" --os:any --cpu:arm --cc:gcc \
  --arm.any.gcc.exe:arm-none-eabi-gcc --arm.any.gcc.linkerexe:arm-none-eabi-gcc --arm.any.gcc.options.linker:-static --gcc.options.always:-w \
  --mm:arc -d:useMalloc -d:standalone --threads:off -d:danger "--nimcache:$out.cache" \
  "--passC:$chip -ffunction-sections -fdata-sections -fno-common" "--passL:$chip $link -Wl,--gc-sections -lm" \
  "$@" "-o:$out" "$program" > "$out.log" 2>&1 || { grep -m5 "rror" "$out.log"; exit 1; }
