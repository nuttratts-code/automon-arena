# 415p: adds up the live-*.json of p_live.gd. usage: python -I p_table.py <game.json> <live files...>
import collections, json, sys
G = json.load(open(sys.argv[1], encoding="utf-8"))
S, P, miss, fights = collections.defaultdict(lambda: [0, 0, 0, 0]), collections.Counter(), [], 0
for f in sys.argv[2:]:
    d = json.load(open(f, encoding="utf-8"))
    fights += int(d["fights"])
    miss += d["miss"]
    for k, v in d["sum"].items():
        for i in range(4): S[k][i] += int(v[i])
    for k, v in d["procs"].items(): P[k] += int(v)
kinds = collections.defaultdict(lambda: [0, 0, 0, 0])
who = collections.defaultdict(set)
for k, v in S.items():
    a, b = k.split(" | ")
    for i in range(4): kinds[b][i] += v[i]
    who[b].add(a.split(" L")[0])
print(fights, "fights · event: count, picture, number, creature already down")
for k, v in sorted(kinds.items()):
    print("%-44s %6d %6d %6d %5d %s" % (k, *v, " ".join(sorted(who[k]))[:70] if v[1] + v[3] < v[0] else ""))
print("\nskills that never fired in these fights:")
for c in G["derived"]["characters"]:
    for i, s in enumerate(c["skills"]):
        for lv in (1, 2, 3):
            if s.get("lv") and lv not in s["lv"]: continue
            if not any(p.startswith("%s L%d #%d" % (c["id"], lv, i)) for p in P): print(" ", c["id"], "L%d" % lv, s["when"], s["do"])
print("\nfirst misses:", *miss[:14], sep="\n ")
