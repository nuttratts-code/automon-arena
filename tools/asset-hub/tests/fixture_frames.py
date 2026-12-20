"""Set 394 (owner C1): test creature T-1 made by the suites themselves, so they never depend on the owner's live WN-1 pictures.
make(base) adds (or replaces) T-1 on the TEST server: a ★ 48x48 still + a ★ 8-frame sheet, form 1 (72x62, pad 12/12/12/2, 150 ms, ไป-กลับ on).
Every frame differs from the still and from the other frames in the belly colour; the body bobs 1 px in frames 3-6."""
import io, json, urllib.parse, urllib.request
from PIL import Image, ImageDraw
ID = "T-1"
PAD = [12, 12, 12, 2]
def _pic(belly, dy=0):
    im = Image.new("RGBA", (48, 48)); d = ImageDraw.Draw(im)
    d.rectangle((10, 14 + dy, 37, 41 + dy), fill=(24, 20, 37, 255))   # outline
    d.rectangle((12, 16 + dy, 35, 39 + dy), fill=(190, 74, 47, 255))  # body
    d.rectangle((16, 28 + dy, 29, 37 + dy), fill=(*belly, 255))       # belly
    d.rectangle((15, 20 + dy, 17, 22 + dy), fill=(255, 255, 255, 255))  # eye
    d.rectangle((14, 42 + dy, 18, 47), fill=(24, 20, 37, 255)); d.rectangle((29, 42 + dy, 33, 47), fill=(24, 20, 37, 255))  # feet stay down
    return im
def _call(base, path, data):
    return json.loads(urllib.request.urlopen(urllib.request.Request(base + path, data=data, method="POST")).read())
def _png(im):
    b = io.BytesIO(); im.save(b, "PNG"); return b.getvalue()
def make(base):
    hub = json.loads(urllib.request.urlopen(base + "/api/hub").read())
    hub["items"][ID] = {"id": ID, "kind": "character", "name": "Test", "tribe": "demon", "tribe2": "", "rarity": "common", "prompts": [], "rounds": [], "notes": "", "inGame": False}
    _call(base, "/api/hub", json.dumps(hub).encode())
    fw, fh = 48 + PAD[0] + PAD[2], 48 + PAD[1] + PAD[3]
    sheet = Image.new("RGBA", (fw * 8, fh))
    for k in range(8):
        sheet.paste(_pic((228, 166 - 6 * k, 114), 1 if 2 <= k <= 5 else 0), (k * fw + PAD[0], PAD[1]))
    up = lambda slot, im, **q: _call(base, "/api/upload?" + urllib.parse.urlencode({"item": ID, "slot": slot, "name": slot + ".png", "form": 1, **q}), _png(im))
    up("still", _pic((234, 212, 170)))
    hub = up("frames", sheet, move="idle")
    hub["items"][ID]["rounds"][-1]["meta"] = {"cols": 8, "rows": 1, "fw": fw, "fh": fh, "n": 8, "ms": 150, "pad": PAD, "pingpong": True}
    _call(base, "/api/hub", json.dumps(hub).encode())
    return ID
