"""Chat size numbers for weekly-review part 0 + round 3 (set 344, owner A2).

Reads the PC chat transcripts (~/.claude/projects/D--GitHub-automon-arena/*.jsonl, top level only =
no subagents), groups them by file date into this week / last week, and prints per week:
chats, peak-size buckets, chats > 200k / > 250k, max, median model calls, median first call
(= fixed load) and the total context read. Numbers only; nothing is written. PC only.
Usage: python .claude/skills/weekly-review/chat_sizes.py [days=7]
"""
import glob, json, os, statistics, sys, time

DIR = os.path.expanduser('~/.claude/projects/D--GitHub-automon-arena')
BUCKETS = (170, 200, 215, 230, 250)


def scan(t0, t1):
    rows = []
    for f in glob.glob(os.path.join(DIR, '*.jsonl')):
        if not (t0 <= os.path.getmtime(f) < t1):
            continue
        peak = calls = total = 0
        first = None
        for line in open(f, encoding='utf-8', errors='ignore'):
            if '"usage"' not in line:
                continue
            try:
                o = json.loads(line)
                if o.get('type') != 'assistant':
                    continue
                u = o['message']['usage']
            except (ValueError, KeyError, TypeError):
                continue
            c = u.get('input_tokens', 0) + u.get('cache_read_input_tokens', 0) + u.get('cache_creation_input_tokens', 0)
            calls += 1
            total += c
            peak = max(peak, c)
            if first is None:
                first = c
        if calls:
            rows.append((peak, calls, total, first or 0))
    return rows


def main():
    days = int(sys.argv[1]) if len(sys.argv) > 1 else 7
    now, d = time.time(), 86400
    for name, a, b in (('this week', now - days * d, now), ('last week', now - 2 * days * d, now - days * d)):
        r = scan(a, b)
        if not r:
            print(name, ': no transcripts')
            continue
        peaks = [x[0] / 1000 for x in r]
        edges = (0,) + BUCKETS + (10**9,)
        buck = ' · '.join('%s %d' % ('<%d' % hi if lo == 0 else '>%d' % lo if hi == 10**9 else '%d-%d' % (lo, hi),
                                     sum(lo <= p < hi for p in peaks)) for lo, hi in zip(edges, edges[1:]))
        print('%s: chats %d | >200k %d | >250k %d | max %dk | median calls %s | median first call %dk | context read %.2f B'
              % (name, len(r), sum(p > 200 for p in peaks), sum(p > 250 for p in peaks), max(peaks),
                 statistics.median(x[1] for x in r), statistics.median(x[3] for x in r) / 1000,
                 sum(x[2] for x in r) / 1e9))
        print('   peak buckets (k):', buck)


if __name__ == '__main__':
    main()
