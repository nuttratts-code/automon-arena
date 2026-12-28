# set 415g: the rows the game made against the rows the events ask for (own count, not the game's code). python -I check_rows.py <log.json> <speed>
import json, sys
D = json.load(open(sys.argv[1], encoding='utf-8')); sp = int(sys.argv[2]); U = D['units']; out = {}; last = {}; skipped = {}
for e in D['events']:
    if e['t'] > D['until']: break
    if e['k'] == 'dmg':
        last[e['to']] = e
        if e.get('from') is None or e['amount'] <= 0: continue
        f = str(int(e['from'])); to = str(int(e['to']))
        if U[f]['side'] == U[to]['side']: skipped[e['why']] = skipped.get(e['why'], 0) + 1; continue
        r = out.setdefault((round(e['t']), f), {'hit': {}, 'dead': 0, 'us': U[f]['side'] == 0}); r['hit'][to] = r['hit'].get(to, 0) + e['amount']
    elif e['k'] == 'down':
        w = e['who']; b = last.get(w)
        if b is None: continue
        if b.get('from') is None:
            if b['why'] == 'burn': out[(round(e['t']), 'x', w)] = {'hit': {}, 'dead': 1, 'us': U[str(int(w))]['side'] == 1}
            else: skipped['fall by ' + b['why']] = skipped.get('fall by ' + b['why'], 0) + 1
        else: out[(round(b['t']), str(int(b['from'])))]['dead'] = 1
want = [(k[0], r['us']) for k, r in out.items() if r['dead'] or sp < 2 or (sp < 8 and any(v / U[i]['full'] >= .15 for i, v in r['hit'].items()))]
made = [(round(m['t']), m['us']) for m in D['made']]
over = 0; miss = []; pool = list(made)
for t, us in want:
    m = next((p for p in pool if 0 <= p[0] - t <= 150 * sp and p[1] == us), None)
    if m: pool.remove(m)
    elif sum(1 for w in want if w[0] == t) > 3: over += 1   # more than 3 at one moment: only 3 are drawn
    else: miss.append((t, us))
print(f'x{sp}: asked {len(want)} · made {len(made)} · falls {sum(1 for r in out.values() if r["dead"])} · over 3 at once {over} · missing {miss} · extra {pool} · no row on purpose {skipped}')
