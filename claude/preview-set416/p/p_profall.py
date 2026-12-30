# set 416d: python p_profall.py <min ms> <log of p_prof.gd> : per part its slowest picture and the functions in it (with what they call), the probe's own left out
import sys, re
part = ""; ms = 0; seen = {}
for l in open(sys.argv[2], encoding="utf-8", errors="replace"):
    m = re.search(r"the part after: (?:==== )?(.*) \| (\d+) pictures", l)
    if m: part = m.group(1); continue
    m = re.search(r"slow picture (\d+) ms", l)
    if m: ms = int(m.group(1)); continue
    if "INFO     with:" in l and ms >= float(sys.argv[1]):
        fs = [f for f in l.split("with:", 1)[1].strip().split(" · ") if not f.startswith("~")]
        fs = [re.sub(r"^(\S+?)::(\d+)::", r"\1:\2 ", f) for f in fs]
        fs = [f for f in fs if (re.search(r" ([\d.]+) \(x", f) and float(re.search(r" ([\d.]+) \(x", f).group(1)) >= ms * 0.12)]
        key = part
        if not fs: continue # its functions came with the picture beside it
        if key not in seen or seen[key][0] < ms: seen[key] = (ms, fs)
for k, (m, fs) in seen.items(): print("%-40s %4d ms: %s" % (k[:40], m, " · ".join(fs[:9])[:560]))
