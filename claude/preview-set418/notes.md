# Set 418 notes (food pictures)
Verdict 418a (30 Dec 2026): **BLOCKED on the look** - the owner changed it to FF15 before any food picture existed. No game file changed, no gate, values same.
## Done
- Photo picked and downloaded (owner yes): "Tom Yum Goong Noodle Soup - Nok Nok Kitchen at The Cow 2024-03-28.jpg", Wikimedia Commons, Andy Li, CC0, 4032x3024, 3,506,148 bytes. Original: D:/GitHub/automon-scratch/s418-food/tomyum-src.jpg. Crop of the bowl: tomyum-cc0-crop.jpg (here).
- Card mock that works: mock.gd.txt + mock.sh (same files in s418-food). It runs the real game page of s339zzf/g and puts a picture on top of cards 1 and 2 while it runs; no game file changes; ~10 s. `bash D:/GitHub/automon-scratch/s418-food/mock.sh <tag> <picA> <picB> lin 256` -> s418-food/out/<tag>.png.
- r1-card-mock.jpg = that page with the plain photo as a stand-in. **The owner has not seen it.** The window grows from 251 to 367 units high and covers the lower part of the shop cards and the bench; the small icon is hidden on those two cards.
- Close-out 0c changed (owner B1): tests/ is never copied as a folder.
## Not used, for later
- A2 mango sticky rice: wordpress.org/photos/photo/54163ef36e (pbonahora, CC0, 2.3 MB). A3 ramen: commons File:Ramen_with_eggs.jpg (Douglas Paul Perkins, CC0, 3.1 MB). Not downloaded.
- rawpixel.com has a bot check: licence cannot be read there, skip it. Commons search that works: words + `haswbstatement:P275=Q6938433`.
## Traps
- Gemini pictures: both first calls failed, "image generation quota exceeded", reset after ~5 min (HTTP 429); ~23k tokens each were still used. Retry was stopped when the look changed: **no Gemini picture exists.** Make one first, then the second.
- For a cut-out ask for a flat blue #0000FF ground (food has no blue; green and magenta clash with herbs and chili).
- The mock log keeps old runs in the same file: read after the last "=== try".
## Claude's own calls
Picture width 256 px at 1920 wide = ask. Small icon hidden when the big picture is there = ask. Window grows = ask.
