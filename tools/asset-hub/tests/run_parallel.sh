#!/bin/bash
# Hub suites on several test copies at once (set 420, README "Testing on a test copy" step 6d).
# One call per test server, all calls share <outdir>: a suite is taken by the first call that is free (folder q_<suite>).
#   bash tools/asset-hub/tests/run_parallel.sh <T> <port> <outdir> <suite>...     suite = basic, runes, ... (e2e_<suite>.py)
# HUB_HOME = the folder with the owner's hub data, only read (default D:/GitHub/automon-arena).
[ $# -ge 4 ] || { echo "usage: run_parallel.sh <T> <port> <outdir> <suite>..."; exit 2; }
T=$1; P=$2; OUT=$3; shift 3
HERE=$(cd "$(dirname "$0")" && pwd); HOME_HUB=${HUB_HOME:-D:/GitHub/automon-arena}
case "$(basename "$T")" in hubtest*) ;; *) echo "not a test copy (its name must start with hubtest): $T"; exit 2;; esac
[ "$P" != 5177 ] || { echo "5177 is the owner's hub"; exit 2; }
[ -f "$T/art/hub/hub.json" ] || { echo "no hub.json in $T"; exit 2; }
curl -s -m 5 "http://127.0.0.1:$P/api/stillbatches" | grep -qF "$(basename "$T")" || { echo "the server on $P does not run on $T"; exit 2; }

export HUB_ROOT="$T" PYTHONIOENCODING=utf-8
D="$OUT/py_$P"; mkdir -p "$D"
for f in "$HERE"/*.py; do sed -e "s/127\.0\.0\.1:51[0-9][0-9]/127.0.0.1:$P/g" "$f" > "$D/$(basename "$f")"; done

bad=0
for s in "$@"; do
  mkdir "$OUT/q_$s" 2>/dev/null || continue
  cp "$HOME_HUB/art/hub/hub.json" "$T/art/hub/hub.json" && cp -ru "$HOME_HUB/art/hub/files/." "$T/art/hub/files/" || { echo "$s: copy of the hub data failed"; bad=1; continue; }
  L="$OUT/$s.log"; mkdir -p "$OUT/$s"; t0=$SECONDS
  case $s in
    pick|clone|form3) python "$D/e2e_$s.py" "$OUT/$s" "$T" > "$L" 2>&1;;
    *) python "$D/e2e_$s.py" "$OUT/$s" > "$L" 2>&1;;
  esac
  rc=$?; [ $rc = 0 ] || bad=1
  echo "$s exit $rc $((SECONDS - t0))s | $(grep -E 'SUMMARY|passed' "$L" | tail -1) | $(grep -E '^FAIL|Error' "$L" | cut -c1-220 | head -5)"
done
exit $bad
