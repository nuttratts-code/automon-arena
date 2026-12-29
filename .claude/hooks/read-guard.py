# Set 368c 5a (owner C1): refuse a whole-file Read of a claude/**/*.md doc > 40 KB and list its headings.
# Exit 2 + stderr = the Read is blocked and Claude sees the message; exit 0 = the Read goes on.
import json, os, re, sys

LIMIT = 40 * 1024
MAX_HEADINGS = 70

def main():
    try:
        d = json.load(sys.stdin)
    except Exception:
        return 0
    if d.get('tool_name') != 'Read':
        return 0
    ti = d.get('tool_input') or {}
    p = str(ti.get('file_path') or '')
    if ti.get('offset') or ti.get('limit') or ti.get('pages'):
        return 0  # ranged read = allowed
    if not p.lower().endswith('.md'):
        return 0
    parts = re.split(r'[\\/]', p)
    # a "claude" folder whose parent holds CLAUDE.md = this repo or one of its worktrees (not the scratchpad's ...\claude\...)
    inrepo = False
    for i in range(len(parts) - 1):
        if parts[i] == 'claude' and os.path.isfile(os.sep.join(parts[:i] + ['CLAUDE.md']) if parts[:i] else 'CLAUDE.md'):
            inrepo = True
            break
    if not inrepo:
        return 0
    try:
        size = os.path.getsize(p)
    except OSError:
        return 0
    if size <= LIMIT:
        return 0
    heads = []
    try:
        with open(p, encoding='utf-8', errors='replace') as f:
            fence = False
            for n, line in enumerate(f, 1):
                if line.startswith('```'):
                    fence = not fence
                m = None if fence else re.match(r'(#{1,3}) +(\S.*)', line)
                if m:
                    heads.append((len(m.group(1)), n, m.group(2).strip()[:110]))
    except OSError:
        return 0
    if len(heads) > MAX_HEADINGS:
        heads = [h for h in heads if h[0] <= 2]
    out = ['Read guard (set 368c 5a): %s is %d KB > 40 KB - whole-file reads of big claude/ docs are refused.'
           % (os.path.basename(p), size // 1024),
           'Grep the rule id / heading, then Read again with offset + limit (one section). Headings (line: text):']
    out += ['%6d: %s %s' % (n, '#' * lv, t) for lv, n, t in heads[:MAX_HEADINGS]]
    if len(heads) > MAX_HEADINGS:
        out.append('   ... %d more headings - grep for the one you need' % (len(heads) - MAX_HEADINGS))
    sys.stderr.buffer.write(('\n'.join(out) + '\n').encode('utf-8'))
    return 2

if __name__ == '__main__':
    sys.exit(main())
