# Third-party: Claude Code Game Studios (trial, set 327)

- Source: https://github.com/Donchitos/Claude-Code-Game-Studios
- Pinned commit: abc0de79d6ceb0b5d7aa693945849b3937afbe6a (fetched 2026-12-01)
- Licence: MIT, Copyright (c) 2026 Donchitos — full text in CCGS-LICENSE.txt
- Owner OK: set 327 (E1 needed set · F1 trial branch only · G1 team.size individual · first screen = shop)
- Copied unchanged: .claude/skills/{team-ui,ux-design,ux-review}/ · .claude/agents/{ui-programmer,ux-designer,art-director,accessibility-specialist,godot-specialist}.md · .claude/docs/{automation-modes,config-resolution,error-recovery-protocol}.md · .claude/docs/templates/{ux-spec,hud-design,interaction-pattern-library,accessibility-requirements,player-journey}.md + guidance/
- Changed: .claude/docs/technical-preferences.md (engine/input lines filled for Godot) · project.yaml (minimal, ours)
- NOT installed: upstream .claude/hooks/yaml-helper.sh (105 KB script, unread) → replaced by our small stub at the same path.
- Security scan (HARD RULE 9 ②): no curl/wget/eval/base64/sudo/pipe-to-shell in any copied file; only outside links are reference URLs in the accessibility template.
