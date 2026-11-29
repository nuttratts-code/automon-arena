"""set 313 D2: inputs for the hub "ร่างเส้นด้วย GPT" button (server.mjs runs this with a fixed argument list, no shell).

creature.png = the ★ still of the form, x16 nearest on white (pixel sprites only, at most 256x256);
style.png    = the owner's own line drawing (hub setting), flattened on white, at most 1024 px.
Both are re-encoded here, so only plain pictures reach Codex (no metadata, no other bytes).

Run: python -I tools/asset-hub/sketch_prep.py <still.png> <style.png> <empty out dir>
"""
import os, sys
from PIL import Image

still, style, out = sys.argv[1], sys.argv[2], sys.argv[3]
Image.MAX_IMAGE_PIXELS = 4096 * 4096
s = Image.open(still).convert('RGBA')
if s.width > 256 or s.height > 256:
    sys.exit(f'still {s.width}x{s.height} is not a pixel sprite (max 256x256)')
k = 16
bg = Image.new('RGBA', s.size, (255, 255, 255, 255))
bg.alpha_composite(s)
bg.convert('RGB').resize((s.width * k, s.height * k), Image.NEAREST).save(os.path.join(out, 'creature.png'))
t = Image.open(style).convert('RGBA')
bg = Image.new('RGBA', t.size, (255, 255, 255, 255))
bg.alpha_composite(t)
t = bg.convert('RGB')
t.thumbnail((1024, 1024), Image.LANCZOS)
t.save(os.path.join(out, 'style.png'))
print('ok', s.width, s.height)
