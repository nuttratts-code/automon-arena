# set 339zi (21 Dec 2026, PC) — draft of the painted-pieces brief (NOTHING SENT to GPT yet; s342h/g untouched)
Owner order: A1 = popup plates + shop panel + odds strip in one go; owner sees target + our piece + brief first, all edits collected, then ONE GPT call. No port, no F1 batch.
Files: s339zi-1-target-ours.png (in game / our empty piece, 5 pieces) · s339zi-2-line.png (agreed thin line / twice as thick) · s339zi-gpt-1-popups.png + s339zi-gpt-2-shop.png (the 2 templates GPT gets) · brief-draft.txt.
## Pieces (1920 px)
Give-up window 664x296 cut 24 gold · lives popup 360x136 cut 17 silver · message plate 387x56 cut 15 silver (empty board + rest slot) · shop panel 1648x232 cut 26 gold (C1) · odds strip 519.5 wide, lower 44 px only (B4 + S1, top hidden behind the panel).
- "Popup plates" = these 3 only; old popups (scout, runes, log…) belong to the F1 batch.
- Message + lives plates are drawn at the widest TH/EN text (msg 307 320 379 387 · tip 339 360); shorter texts shorten the plain middle.
- Panel = two halves at x1.7 that share 65 px, joined by a soft blend: 1648 px at one piece leaves the line < 2 px, GPT cannot paint that.
- Popups at x1.9, strip at x2.6. Key = green excess (chatgpt.md step 8). Shadows, dividers, the strip's see-through body stay ours.
## Known risk (told to the owner)
chatgpt.md step 8: an exact flat template comes back exact but flat; asking for metal bevel makes the rim ~3 % of the piece width. Our line is 2.2 px (gold) / 1.6 px (silver).
## Asked, open
- U line: U1 (recommended) thin as agreed; GPT's line thicker than ~3 px on screen → not used, our own piece stays · U2 may get up to ~4 px · U3 no GPT call, our own baked pieces are the final ones.
- V body: V1 (recommended) smooth as now (P1) · V2 faint painted texture.
- Other edits to the brief.
## Checks
Templates viewed at full size, corners x4–x6: thickness even, no steps ✓ · strip body made opaque for the template (green shone through) ✓ · no game render this round (339zh's shots reused, sample unchanged).
## Rebuild
`python s339zi_brief.py <339zh shots root> <s342h/g> <out>` (root = the folder with 1920x1080/ + r-*.log; made by ../s339zh/run.sh).
## Next
1. Owner's U V + edits → final brief → one GPT call (templates 1 + 2, then s339zi-1 crops for mood) → key, zoom x4 gate, 1:1 sheet in game vs ours vs GPT, TH + EN. 2. F1 batch (../s339zf/notes.md). Rule R → claude/ui-patterns.md at the port.
