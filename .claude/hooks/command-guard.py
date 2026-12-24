# Set 409 B1 (owner, 24 Dec 2026): PreToolUse on Bash / PowerShell. Refuses three things that text rules missed:
#   1. commits that sweep in every changed file (sets 358 + 364b put the owner's live hub.json on main)
#   2. a key-shaped string in what is about to be committed or pushed (HARD RULE 9)
#   3. opening a URL / page in the owner's own browser (set 376 replaced the owner's hub tab with unsaved work)
# Exit 2 + stderr = refused, Claude sees the message; exit 0 = goes on. Read-only. Any error = let it through:
# this is a guard against slips, not a wall, so the grep in security.md still applies.
import json, os, re, shlex, subprocess, sys

KEYS = re.compile(
    r"sk-ant-[\w-]{20,}|sk-(?:proj-)?[A-Za-z0-9]{32,}|gh[pousr]_[A-Za-z0-9]{36}|github_pat_\w{40,}|glpat-[\w-]{20}"
    r"|AIza[\w-]{35}|AKIA[0-9A-Z]{16}|xox[abprs]-[\w-]{20,}|-----BEGIN (?:[A-Z]+ )?PRIVATE KEY-----")
HEREDOC = re.compile(r"<<-?\s*(['\"]?)(\w+)\1[^\n]*\n.*?\n\s*\2(?=\W|$)", re.S)
OPENERS = {"start-process", "saps", "start", "explorer", "xdg-open", "open", "ii", "invoke-item"}
BROWSERS = {"chrome", "msedge", "firefox", "brave", "opera"}
PAGE = re.compile(r"^(https?://|file:)|\.html?$", re.I)
MAX = 8_000_000


def segments(cmd, powershell):
    lex = shlex.shlex(HEREDOC.sub(" ", cmd), posix=True, punctuation_chars=";&|()\n")
    lex.whitespace, lex.commenters, lex.whitespace_split = " \t\r", "", True
    if powershell:
        lex.escape = "`"
    seg = []
    for tok in lex:
        if tok and not tok.strip(";&|()\n"):
            if seg:
                yield seg
            seg = []
        else:
            seg.append(tok)
    if seg:
        yield seg


def git(cwd, *args):
    out = subprocess.run(["git", "-C", cwd, *args], capture_output=True, timeout=10).stdout[:MAX]
    return out.decode("utf-8", "replace")


def key_in(text):
    """Name of the file (or '?') whose added lines hold a key-shaped string."""
    name = "?"
    for line in text.split("\n"):
        if line.startswith("+++ "):
            name = line[6:] if line.startswith("+++ b/") else line[4:]
        elif line.startswith("+") and KEYS.search(line):
            return name
    return None


def key_in_files(cwd, paths):
    for p in paths:
        full = os.path.join(cwd, p)
        if os.path.isfile(full) and os.path.getsize(full) <= MAX:
            with open(full, encoding="utf-8", errors="replace") as f:
                if KEYS.search(f.read()):
                    return p
    return None


def check_git(seg, cwd):
    i = 1
    while i < len(seg) and seg[i].startswith("-"):
        if seg[i] == "-C" and i + 1 < len(seg):
            cwd = os.path.join(cwd, seg[i + 1])
        i += 2 if seg[i] in ("-C", "-c") else 1
    if i >= len(seg):
        return None
    sub, args = seg[i], seg[i + 1:]
    found = None
    if sub == "add":
        paths = [a for a in args if not a.startswith("-")]
        sweep = {"-A", "--all", "-u", "--update"} & set(args)
        if (sweep and not paths) or {".", "./", "*", ":/"} & set(paths):
            return "this stages every changed file. Stage by name: git add <file> <file>"
        found = key_in_files(cwd, paths)
    elif sub == "commit":
        opts = args[:args.index("--")] if "--" in args else args
        # -a alone or first in a cluster (-am); letters after m/F/C/c/t/S/u are that option's value
        if "--all" in opts or any(re.match(r"-[^-mFCctSu\W]*a", o) for o in opts):
            return "this commits every changed file. Commit by name: git commit -m \"...\" -- <file> <file>"
        found = key_in(git(cwd, "diff", "HEAD", "-U0", "--no-color", "--no-ext-diff"))
    elif sub == "push":
        found = key_in(git(cwd, "log", "-p", "-U0", "--no-color", "--no-ext-diff", "HEAD", "--not", "--remotes"))
    if found:
        return ("a key-shaped string is in %s. Never commit or push keys (HARD RULE 9): take it out; if it is already in "
                "a commit, stop and tell the owner, the key must be replaced" % found)
    return None


def check_browser(seg):
    names = [re.sub(r"\.exe$", "", re.split(r"[\\/]", t)[-1].lower()) for t in seg]
    opens = names[0] in OPENERS or (names[0] == "cmd" and "start" in names) or "webbrowser" in names
    if names[0] in BROWSERS and not any(t.startswith("--headless") for t in seg):
        opens = True
    if opens and any(PAGE.search(t) for t in seg[1:]):
        return ("this opens a page in the owner's own browser and can replace a tab with unsaved work (set 376). "
                "Use the app's built-in browser pane, or give the owner the link to click")
    return None


def main():
    d = json.loads(sys.stdin.buffer.read().decode("utf-8", "replace") or "{}")
    cmd = str((d.get("tool_input") or {}).get("command") or "")
    if not re.search(r"\bgit\b|https?://|file:|\.html?\b", cmd):
        return 0
    cwd = d.get("cwd") or os.getcwd()
    for seg in segments(cmd, d.get("tool_name") == "PowerShell"):
        while seg and re.match(r"\w+=|(then|do|else|time|sudo|\{|!)$", seg[0]):
            seg = seg[1:]
        if not seg:
            continue
        if seg[0] == "cd" and len(seg) > 1:
            cwd = os.path.join(cwd, seg[1])
            continue
        why = check_git(seg, cwd) if re.sub(r"\.exe$", "", seg[0]) == "git" else check_browser(seg)
        if why:
            print("command-guard (set 409 B1): refused, " + why + ".", file=sys.stderr)
            return 2
    return 0


if __name__ == "__main__":
    try:
        code = main()
    except Exception:
        code = 0
    sys.exit(code)
