# set 415l: the six bosses' hub pictures (★ still + ★ idle frames) into the SAMPLE only. tools/asset-hub/export_pics.py skips B1..B6 (ID_RE);
# this runs its own functions with the boss ids into a temp folder, then adds the results to the sample's data (other creatures untouched).
# usage (repo root): python claude/preview-set415/k/l_bosses.py <temp folder> [<sample data folder>]
import json
import os
import re
import shutil
import sys

sys.path.insert(0, "tools/asset-hub")
import export_pics as E

TMP = sys.argv[1]
DATA = sys.argv[2] if len(sys.argv) > 2 else "D:/GitHub/automon-scratch/s339zzf/g/data"
IDS = ["B1", "B2", "B3", "B4", "B5", "B6"]
E.ID_RE = re.compile(r"^B[1-6]$")
sys.argv = ["export_pics.py", "art/hub", os.path.join(TMP, "units")]
E.main()

hub = json.load(open("art/hub/hub.json", encoding="utf-8"))
new = json.load(open(os.path.join(TMP, "units_stage.json"), encoding="utf-8"))["units"]
assert sorted(new) == IDS, sorted(new)
sh_path, st_path = os.path.join(DATA, "unit_shadows.json"), os.path.join(DATA, "units_stage.json")
sh, st = json.load(open(sh_path, encoding="utf-8")), json.load(open(st_path, encoding="utf-8"))
for b in IDS:
    it = hub["items"][b]
    pic, fr = E.used_pic(it), E.used_frames(it)
    if new[b]["n"] > 1:  # empty room around the still: the game leaves it out of the default size (one dot = one size on still and sheet)
        new[b]["pad"] = fr["meta"]["pad"]
    st["units"][b] = new[b]
    for sub in ("units", "units_stage"):
        shutil.copyfile(os.path.join(TMP, sub, b + ".png"), os.path.join(DATA, sub, b + ".png"))
    sh["names"][b] = it["name"]
    s = it.get("shadow")
    if s:  # feet set on a picture of another size: moved by the known padding, the hub's own carryFeet (app.js)
        src = next(r for r in it["rounds"] if r["id"] == s["round"])
        a = [0, 0] if src["slot"] in ("still", "cut") else src["meta"]["pad"][:2]
        p = new[b].get("pad", [0, 0, 0, 0])
        size = [new[b]["fw"], new[b]["fh"]]
        sh["units"][b]["feet"] = [round((s["feet"][i] * s["size"][i] - a[i] + p[i]) / size[i], 4) for i in (0, 1)]
        sh["units"][b]["size"] = size
    print(b, it["name"], "| still", pic["file"][-12:], "| frames", fr["file"][-12:] if fr else "-", "| flip", bool(pic.get("flip")),
          "|", new[b], "| feet", sh["units"][b]["feet"] if s else "not set", "| size set", bool(it.get("scale")))
for path, d in ((sh_path, sh), (st_path, st)):
    txt = json.dumps(d, ensure_ascii=False, indent=1) + "\n"
    open(path, "w", encoding="utf-8", newline="\n").write(txt)
