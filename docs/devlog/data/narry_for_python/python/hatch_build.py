"""Compiles narry's C ABI (capi.nim) and puts the library in the wheel. After nimaki's."""
import subprocess
import sys
import sysconfig
from pathlib import Path

from hatchling.builders.hooks.plugin.interface import BuildHookInterface

LIBRARY = {"darwin": "libnarry.dylib", "win32": "narry.dll"}.get(sys.platform, "libnarry.so")


class NimLibrary(BuildHookInterface):
    def initialize(self, version, build_data):
        here = Path(self.root)
        # arc and malloc: Python calls from threads that Nim did not start; and Ctrl-C stays Python's
        subprocess.run(["nim", "c", "--app:lib", "-d:release", "-d:strip", "--mm:arc", "-d:useMalloc", "-d:noSignalHandler",
                        "--hints:off", "--warnings:off", f"--path:{here.parents[4] / 'src'}",
                        f"-o:{here / 'src/narry' / LIBRARY}", str(here.parent / "capi.nim")], check=True)
        build_data["artifacts"].append(f"src/narry/{LIBRARY}")
        build_data["pure_python"] = False
        build_data["tag"] = f"py3-none-{sysconfig.get_platform().replace('-', '_').replace('.', '_')}"
