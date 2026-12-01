#!/usr/bin/env bash
# Automon Arena stub (set 327 trial). Replaces the 105 KB upstream CCGS
# yaml-helper.sh, which was NOT installed (unread outside code, HARD RULE 9).
# Only answers `resolve_config --keys a,b,...` with fixed trial values.
# Change values here (owner picks: team.size individual = G1, set 327; automation collaborative = ask every decision, owner rule set 299).
declare -A V=( [rigor]=standard [review_mode]=lean [automation]=collaborative [workflow]=standard
  [docs.density]=lean [story_granularity]=coarse [qa.level]=light [team.size]=individual [project.stage]=production )
[ "$1" = "resolve_config" ] || { echo "stub: only resolve_config is supported" >&2; exit 0; }
keys="rigor,review_mode,automation,workflow,docs.density,story_granularity,qa.level,team.size,project.stage"
[ "$2" = "--keys" ] && [ -n "$3" ] && keys="$3"
echo "=== CCGS Config (Automon stub; fixed values in .claude/hooks/yaml-helper.sh) ==="
IFS=',' read -ra K <<< "$keys"
for k in "${K[@]}"; do echo "$k: ${V[$k]:-not set} (stub)"; done
