# set 415q, TRY-OUT copy only (automon-scratch/s415q/g): debuffs = the picture of the opposite buff, turning the other way, opposite colour.
# usage: python -I q_build.py <game root>. ALT in afx_buf.gd = which colour pair (0 = exact opposite, 1 = Claude's advice)
import sys
root = sys.argv[1]
assert "s415q" in root, "only the try-out copy"
def sub(name, pairs):
    p = root + "/scripts/ui/" + name
    s = open(p, encoding="utf-8", newline="").read()
    for a, b in pairs:
        assert s.count(a) == 1, (name, s.count(a), a[:70])
        s = s.replace(a, b)
    open(p, "w", encoding="utf-8", newline="").write(s)

sub("afx_buf.gd", [
    ('"cdPct": "cool", "cleanse": "clean"}', '"cdPct": "cool", "cleanse": "clean", "hpCut": "hpcut", "cdSlowPct": "slow", "freeze": "slow", "stun": "slow", "silence": "slow"}'),
    ('static func color(kind: String) -> Color:\n', '''# 415q: the opposite of a buff = its own picture backwards. [exact opposite, advice] of [colour, deep]
static var ALT := 0
const BACK := {"hpcut": [[Color(1.0, 0.36, 0.84), Color(0.45, 0.02, 0.36)], [Color(0.86, 0.07, 0.13), Color(0.24, 0.0, 0.03)]],
	"slow": [[Color(0.32, 1.0, 0.51), Color(0.02, 0.42, 0.20)], [Color(0.55, 0.60, 0.72), Color(0.09, 0.10, 0.18)]]}
static func color(kind: String) -> Color:
	if BACK.has(kind): return BACK[kind][ALT][0]
'''),
    ('static func deep(kind: String) -> Color:\n', 'static func deep(kind: String) -> Color:\n\tif BACK.has(kind): return BACK[kind][ALT][1]\n'),
    ('"way": 1.0 if int(v["side"]) == 0 else -1.0})', '"way": (1.0 if int(v["side"]) == 0 else -1.0) * (-1.0 if BACK.has(kind) else 1.0)})'),
    # the heal backwards: the ring goes from the head to the feet, the light flows out of the body
    ('\t\tif f["kind"] in ["heal", "clean"]:', '\t\tif f["kind"] == "hpcut":\n\t\t\th = LAST - h\n\t\t\to["h"] = h\n\t\tif f["kind"] in ["heal", "clean", "hpcut"]:'),
    ('\tvar h: float = f["t"]\n\tvar px := minf(float(f["px"]), 0.05)\n\tvar end_', '\tvar h: float = LAST - float(f["t"]) if f["kind"] == "hpcut" else float(f["t"])\n\tvar px := minf(float(f["px"]), 0.05)\n\tvar end_'),
    # the squares of a buff climb, those of a debuff sink
    ('"h": o["h"], "seed": float(int(o["seed"]) % 97), "body": b, "px": px,', '"h": RISE_END - float(o["h"]) if o.get("back", false) else o["h"], "seed": float(int(o["seed"]) % 97), "body": b, "px": px,'),
    ('"body": Vector2(rx, tall), "fade": left(f)}', '"body": Vector2(rx, tall), "fade": left(f), "back": f["kind"] == "slow"}'),
])
sub("battle_view.gd", [
    ('\tvar bare: bool = e["k"] in ["cdPct", "cleanse"]\n', '\tvar bare: bool = e["k"] in ["cdPct", "cleanse"] or (e["k"] == "buff" and str(e.get("what")) in ["cdSlowPct", "freeze", "stun", "silence"]) # 415q\n'),
    ('if e["k"] == "buff" else str(e["k"])\n\tif not AFX', 'if e["k"] == "buff" else ("hpCut" if e["k"] == "maxhp" else str(e["k"]))\n\tif not AFX'),
    ('\t_num(int(e["to"]), float(e["amount"]), "+" + what)\n', '\t_num(int(e["to"]), float(e["amount"]), "hpCut" if what == "hpCut" else "+" + what) # 415q: something lost = white number\n'),
    ('"cdPct", "cleanse"]: _good(e)', '"cdPct", "cleanse", "maxhp"]: _good(e)'),
])
sub("dmg_num.gd", [('"+hpUp": "hp"}', '"+hpUp": "hp", "hpCut": "hpcut"}')])
print("built")
