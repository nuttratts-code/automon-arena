"""Chat numbers + the owner's messages for weekly-review (set 344 A2, fixed set 397 E1).

Reads the PC chat transcripts (~/.claude/projects/D--GitHub-automon-arena/*.jsonl, top level only =
no subagents). A chat belongs to the day of its last message (not the file date), and a model call is
counted once (a transcript repeats its usage on every content block of the same message).
Read only; prints to the screen, writes nothing. PC only.
Usage: python .claude/skills/weekly-review/chat_sizes.py [days=7]           numbers, this period vs the one before
       python .claude/skills/weekly-review/chat_sizes.py --owner [days=7]   owner messages + unanswered last questions
The --owner output is private chat text: never commit or quote it.
"""
import glob, json, os, re, statistics, sys
from datetime import datetime, timedelta, timezone

DIR = os.path.expanduser('~/.claude/projects/D--GitHub-automon-arena')
BUCKETS = (170, 200, 215, 230, 250)
PASTE = re.compile(r'\s*(อ่าน claude/handoff|\[|Something went wrong|This session is being continued)')
QUESTION = re.compile(r'(\?|ไหม|มั้ย)[^\n]{0,60}$')


def texts(c):
    if isinstance(c, str):
        return [c]
    return [b.get('text', '') for b in c or [] if isinstance(b, dict) and b.get('type') == 'text']


def read(f):
    r = dict(id=os.path.basename(f)[:6], end='', peak=0, calls=0, total=0, first=0, owner=[], last='', closed=False)
    seen = set()
    for line in open(f, encoding='utf-8', errors='ignore'):
        try:
            o = json.loads(line)
        except ValueError:
            continue
        m, t = o.get('message') or {}, o.get('timestamp') or ''
        if not isinstance(m, dict) or o.get('isSidechain'):
            continue
        r['end'] = max(r['end'], t)
        c = m.get('content')
        if o.get('type') == 'assistant':
            u = m.get('usage')
            if u and m.get('id') not in seen:
                seen.add(m.get('id'))
                n = sum(u.get(k) or 0 for k in ('input_tokens', 'cache_read_input_tokens', 'cache_creation_input_tokens'))
                r['calls'] += 1
                r['total'] += n
                r['peak'] = max(r['peak'], n)
                r['first'] = r['first'] or n
            for x in texts(c):
                if len(x) > 80:
                    r['last'] = x.strip()
            if isinstance(c, list) and any(b.get('type') == 'tool_use' and (b.get('input') or {}).get('skill') == 'close-out' for b in c):
                r['closed'] = True
        elif o.get('type') == 'user' and not o.get('isMeta'):
            x = re.sub(r'<system-reminder>.*?</system-reminder>', '', ' '.join(texts(c)), flags=re.S).strip()
            if x and not x.startswith('<'):
                r['last'] = ''  # the owner answered
                if not PASTE.match(x):
                    r['owner'].append((t, x))
    return r


def numbers(name, r):
    if not r:
        return print(name, ': no transcripts')
    peaks = [x['peak'] / 1000 for x in r]
    edges = (0,) + BUCKETS + (10**9,)
    buck = ' · '.join('%s %d' % ('<%d' % hi if lo == 0 else '>%d' % lo if hi == 10**9 else '%d-%d' % (lo, hi),
                                 sum(lo <= p < hi for p in peaks)) for lo, hi in zip(edges, edges[1:]))
    print('%s: chats %d | >200k %d | >250k %d | max %dk | median calls %s | median first call %dk | context read %.2f B'
          % (name, len(r), sum(p > 200 for p in peaks), sum(p > 250 for p in peaks), max(peaks),
             statistics.median(x['calls'] for x in r), statistics.median(x['first'] for x in r) / 1000,
             sum(x['total'] for x in r) / 1e9))
    print('   peak buckets (k):', buck)


def main():
    args = sys.argv[1:]
    owner = '--owner' in args
    days = next((int(a) for a in args if a.isdigit()), 7)
    sys.stdout.reconfigure(encoding='utf-8')
    now = datetime.now(timezone.utc)
    cut = [(now - timedelta(days=days * k)).strftime('%Y-%m-%dT%H:%M') for k in (1, 2)]
    # a chat's last message is never newer than its file, so older files can be skipped unread
    old = (now - timedelta(days=days * (1 if owner else 2))).timestamp()
    rows = [read(f) for f in glob.glob(os.path.join(DIR, '*.jsonl')) if os.path.getmtime(f) >= old]
    rows = [r for r in rows if r['calls']]
    this = [r for r in rows if r['end'] >= cut[0]]
    if not owner:
        numbers('this period', this)
        numbers('period before', [r for r in rows if cut[1] <= r['end'] < cut[0]])
        return
    one = lambda s: re.sub(r'\s+', ' ', s)
    print('== owner messages (UTC · chat · text)')
    for t, i, x in sorted((t, r['id'], x) for r in this for t, x in r['owner'] if t >= cut[0]):
        print(t[5:16], i, one(x)[:160])
    print('== last question without an answer (chat not closed out)')
    for r in sorted(this, key=lambda r: r['end']):
        if not r['closed'] and QUESTION.search(r['last']):
            print(r['end'][5:16], r['id'], one(r['last'])[-220:])


if __name__ == '__main__':
    main()
