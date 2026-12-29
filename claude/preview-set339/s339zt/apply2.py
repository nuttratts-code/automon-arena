"""set 339zt L1 (owner, 22 Dec): text windows as tall as their text. usage: python -I apply2.py <game root>
Cause: pop.gd _fit() read the height before the labels had wrapped at the window's width (456 instead of 235 UI, measured)."""
import shutil, sys
from pathlib import Path

p = Path(sys.argv[1]) / "scripts/ui/pop.gd"
b = p.read_bytes()
crlf = b"\r\n" in b
s = b.decode("utf-8").replace("\r\n", "\n")


def sub(s, old, new):
    assert s.count(old) == 1, (s.count(old), old)
    return s.replace(old, new)


s = sub(s, "	resized.connect(_fit)\n", "	resized.connect(_fit)\n	_body.minimum_size_changed.connect(_fit) # 339zt L1: the labels wrap after the first layout → measure again, else the window stays far too tall\n")
s = sub(s, "	var h := minf(_body.get_combined_minimum_size().y + 24.0, size.y - 24.0)\n", "	_body.custom_minimum_size.x = w - 28.0 # width first: the height depends on it\n	var h := minf(_body.get_combined_minimum_size().y + 24.0, size.y - 24.0)\n")
s = sub(s, "	_scroll.custom_minimum_size = Vector2(w - 28.0, h - 24.0)\n	_body.custom_minimum_size.x = w - 28.0\n", "	_scroll.custom_minimum_size = Vector2(w - 28.0, h - 24.0)\n")
shutil.copy2(p, str(p) + ".bak-s339zt")
p.write_bytes((s.replace("\n", "\r\n") if crlf else s).encode("utf-8"))
print("written", p)
