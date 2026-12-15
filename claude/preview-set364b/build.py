"""set 364b sample: embed the HL-1 f3 star + guessed parts into r1-src.html -> r1.html.
Usage: python -I build.py <still.png> <guess.json> <src.html> <out.html>
"""
import sys, json
from PIL import Image

png, guess, src, out = sys.argv[1:5]
im = Image.open(png).convert('RGBA')
w, h = im.size
px = [(r << 24 | g << 16 | b << 8 | a) if a else 0 for (r, g, b, a) in im.getdata()]
g = json.load(open(guess, encoding='utf-8'))
assert g['w'] == w and g['h'] == h
data = {'w': w, 'h': h, 'px': px, 'labels': g['labels'], 'names': g['names']}
html = open(src, encoding='utf-8').read()
assert '/*DATA*/null' in html
html = html.replace('/*DATA*/null', json.dumps(data, ensure_ascii=False, separators=(',', ':')))
open(out, 'w', encoding='utf-8', newline='\n').write(html)
print('wrote', out, len(html), 'bytes')
