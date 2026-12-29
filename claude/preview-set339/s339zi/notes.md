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
## Owner's answer (21 Dec): NO GPT CALL = U3
Shown the sheets, the owner asked "อันที่คุณทำมาให้ดูในตัวอย่างมันใช้ไม่ได้หรอ อันนี้ก็ดีอยู่แล้วนะ" → our own baked plates are the final pieces for these 5 frames (thin line, smooth body as agreed). V and the brief edits fall away; brief-draft.txt + the 2 templates stay only as a record.
- This is an exception to "painted pieces, no own lines" (ui-preview 5c 5) for these 5 plates: they are baked pictures, not StyleBox lines, and the owner judged them good.
- For the port (on the owner's order only): bake each plate as a texture at 2x its 1920 size (set 337 recipe, mipmaps on, one texture per size), message + lives plates: shorten the plain middle per text; check 1600 + phone sizes (ไม่ได้ตรวจ yet).
## Checks
Templates viewed at full size, corners x4–x6: thickness even, no steps ✓ · strip body made opaque for the template (green shone through) ✓ · no game render this round (339zh's shots reused, sample unchanged).
## Rebuild
`python s339zi_brief.py <339zh shots root> <s342h/g> <out>` (root = the folder with 1920x1080/ + r-*.log; made by ../s339zh/run.sh).
## Next (339zj)
F1 batch: the other frames against rule R (table in ../s339zf/notes.md), drawn with the same plate recipe, outside samples only. Ask first: lone X = something to press? · tribe strip · detail panel. Rule R → claude/ui-patterns.md at the port; no port until the owner orders it.
