# 415p: which burn / shock puts and damages get NO picture on the field (same rule as battle_view.gd _fx_ahead / _fx_beat). usage: python -I p_gap.py <golden battles file> <battles>
import json, sys, collections
P = collections.Counter(); W = collections.Counter(); C = collections.defaultdict(collections.Counter)
def find(o):  # the events list and uid -> id, wherever they are
    if isinstance(o, dict):
        for k, v in o.items():
            if k in ("log", "events") and isinstance(v, list) and v and isinstance(v[0], dict) and "k" in v[0]: return v
            r = find(v) if k == "res" else None
            if r: return r
n = 0
for line in open(sys.argv[1], encoding="utf-8"):
    if n >= int(sys.argv[2]): break
    rec = json.loads(line); ev = find(rec)
    if not ev:
        print("no events", list(rec), list(rec.get("res", {}))[:12]); break
    n += 1
    ids = {}
    def walk(o):
        if isinstance(o, dict):
            if "uid" in o and "id" in o: ids[o["uid"]] = o["id"]
            for v in o.values(): walk(v)
        elif isinstance(o, list):
            for v in o: walk(v)
    walk(rec.get("a")); walk(rec.get("b")); walk({k: v for k, v in rec["res"].items() if k not in ("log", "events")}); walk(ev)
    for i, x in enumerate(ev):
        if x["k"] in ("burn", "shock") and x.get("from") is not None:
            same = [y for y in ev[max(0, i - 80):i + 80] if abs(y["t"] - x["t"]) <= 1]
            sets = [y for y in same if y["k"] == "set" and y.get("who") == x["from"] and y.get("target") is not None]
            hit = {y["to"] for y in same if y["k"] == "dmg" and y.get("why") == "hit" and y.get("from") == x["from"]}
            c = "no attack of its own (reaction / timer)" if not sets else "shown" if x["to"] in hit or x["to"] in [s["target"] for s in sets] else "put on one that was not hit"
            P[c] += 1
            if c != "shown": C[c][str(ids.get(x["from"], x["from"]))] += 1
        if x["k"] == "dmg": W[str(x.get("why"))] += 1
print(n, "battles", dict(P)); print("damage by why", dict(W))
for c in C: print(c, C[c].most_common(14))
