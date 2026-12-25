"""Where the bytes of a program are: the sizes of its functions, added by the file they come from."""
import collections, json, re, subprocess, sys
def parts(elf):
    total = collections.Counter()
    for line in subprocess.run(["arm-none-eabi-nm", "-S", elf], capture_output=True, text=True).stdout.splitlines():
        w = line.split()
        if len(w) != 4 or w[2] not in "TtRrWV": continue
        m = re.search(r"Znimarray(Z\w+)$", w[3])
        if m: name = m[1].split("Z")[-1].replace("OOZ", "")
        elif "__system" in w[3] or "Zsystem" in w[3] or w[3].startswith("nim") or "std" in w[3]: name = "Nim"
        else: name = "C's libraries"
        total[name] += int(w[1], 16)
    return dict(total.most_common())
if __name__ == "__main__":
    for elf in sys.argv[1:]: print(elf, json.dumps(parts(elf)))
