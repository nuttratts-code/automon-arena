# set 364g r7 (sample only): cut-out mode uses the picture open in the editor (owner A3 B1 C1 D1)
# parts guessed per picture in the page (r7-guess.js = JS port of preview-set364b/guess.py, same result on HL-1/HL-4/WY-1/SF-1)
# B1 head side = hub ⇋ (mirrorOf: a mirrored picture has its head on the file's left) + button "หัวอยู่อีกด้าน" (re-guess, undoable)
# C1 first values: HL-1 = the HL-1 idle note, every other picture = all 0 · D1 state per picture in localStorage 's364g:<item>:<round>:<frame|s>'
# the cut canvas is mirrored like the editor canvas; ซ้าย-ขวา / หมุน values are what the SCREEN shows (file values flipped for a mirrored picture)
# usage: python -I r7-patch-open.py <asset-hub copy folder>   (run AFTER r6-patch-undo.py)
import sys, re, pathlib
root = pathlib.Path(sys.argv[1]); here = pathlib.Path(__file__).resolve().parent
app = root / 'app.js'
s = app.read_text(encoding='utf-8')
assert 's364f r6' in s and 's364g r7' not in s, 'run on an r6 copy, once'

def rep(old, new):
    global s
    assert s.count(old) == 1, (s.count(old), old[:80])
    s = s.replace(old, new)

# 1) the embedded HL-1 data goes; the picture comes in through CUT.open()
n = len(re.findall(r"    const D = \{[^\n]*\};\n    const CW = D\.w, CH = D\.h, KEY = 's364e-hl1', PX = Uint32Array\.from\(D\.px\);\n", s))
assert n == 1, n
s = re.sub(r"    const D = \{[^\n]*\};\n    const CW = D\.w, CH = D\.h, KEY = 's364e-hl1', PX = Uint32Array\.from\(D\.px\);\n",
           lambda _: "    // s364g r7: the picture open in the editor (CUT.open) — parts guessed per picture, state per picture\n"
                     "    let D = null, CW = 1, CH = 1, KEY = '', PX = new Uint32Array(1), PIC = null, MX = false;\n"
                     + (here / 'r7-guess.js').read_text(encoding='utf-8'), s)
rep("      preset(S);\n      return S;\n", "      if (PIC && PIC.hl1) preset(S); // C1: only HL-1 starts from its idle note, the rest from 0\n      return S;\n")
rep("const S = { labels: D.labels.flat(), parts:", "const S = { side: D.side, labels: D.labels.slice(), parts:")
rep("    let S = load() || fresh();\n", "    let S = null;\n")
rep("    const UK = ['labels', 'parts', 'table', 'N', 'ms', 'pp', 'hold', 'fill', 'sel'];\n", "    const UK = ['labels', 'parts', 'table', 'N', 'ms', 'pp', 'hold', 'fill', 'sel', 'side'];\n")
rep("    let hist = [snap()], hpos = 0;\n", "    let hist = [], hpos = 0;\n")
# 2) screen values → file values for a mirrored picture (move left-right and turn flip)
rep("        const [dx, dy, a] = (S.table[p.id] && S.table[p.id][f]) || [0, 0, 0];\n        const src = rotated(p.id, a);",
    "        let [dx, dy, a] = (S.table[p.id] && S.table[p.id][f]) || [0, 0, 0];\n        if (MX) { dx = -dx; a = -a; } // s364g r7: the table holds what the screen shows\n        const src = rotated(p.id, a);")
rep("const x = (px + t[0] + 0.5) * zz,", "const x = (px + (MX ? -t[0] : t[0]) + 0.5) * zz,")
rep("    function cell(e) { const r = ccv.getBoundingClientRect(); return [Math.floor((e.clientX - r.left) / r.width * CW), Math.floor((e.clientY - r.top) / r.height * CH)]; }",
    "    function cell(e) { const r = ccv.getBoundingClientRect(), x = Math.floor((e.clientX - r.left) / r.width * CW); return [MX ? CW - 1 - x : x, Math.floor((e.clientY - r.top) / r.height * CH)]; }")
# 3) rig download names the real picture; reset = guess again (same head side); + "หัวอยู่อีกด้าน"
rep("star: 'art/hub/files/HL-1/still_f3_2026-12-15_a071b51c.png',", "star: PIC.file, frame: PIC.frame, mirrored: MX, side: S.side,")
rep("a.download = 'rig-HL-1-f3.json';", "a.download = 'rig-' + PIC.name + '.json';")
rep("stop(); S = fresh(); fcur = 0; save(); swSync(); changed(); };",
    "stop(); D = guessParts(S.side); S = fresh(); fcur = 0; save(); swSync(); changed(); };\n"
    "    const sideB = h('button', { class: 'pxed-mini', title: 'Claude เดาหัวผิดด้าน? กดเพื่อเดาชิ้นใหม่โดยให้หัวอยู่อีกด้าน (ย้อนได้ Ctrl+Z)' }, 'หัวอยู่อีกด้าน');\n"
    "    resetB.parentElement.append(sideB);\n"
    "    sideB.onclick = () => { stop(); const keep = { ms: S.ms, pp: S.pp, hold: S.hold, fill: S.fill, mark: S.mark, v: S.v }; D = guessParts(1 - S.side); S = Object.assign(fresh(), keep); fcur = 0; swSync(); changed(); toast(S.parts.some((p) => p.id === 2) ? 'เดาใหม่แล้ว หัวอยู่อีกด้าน' : 'เดาใหม่แล้ว (ไม่เจอหัว)'); };")
# 4) open(): called each time cut mode turns on, with the main picture as it is now (all visible layers)
rep("    ppIn.checked = !!S.pp; swSync(); rebuild(); drawParts(); drawTable(); setTool('look');\n",
    "    function open(imgData, pic) {\n"
    "      stop(); PIC = pic; MX = !!pic.mx; CW = imgData.width; CH = imgData.height; KEY = pic.key; tmp.width = CW; tmp.height = CH;\n"
    "      const d = imgData.data; PX = new Uint32Array(CW * CH);\n"
    "      for (let i = 0; i < CW * CH; i++) { const o = i * 4; if (d[o + 3]) PX[i] = ((d[o] << 24) | (d[o + 1] << 16) | (d[o + 2] << 8) | d[o + 3]) >>> 0; }\n"
    "      S = load();\n"
    "      if (!S && pic.oldKey) { const k = KEY; KEY = pic.oldKey; S = load(); KEY = k; if (S) S.side = 0; } // r5/r6 HL-1 work in this browser carries over\n"
    "      if (!S) { D = guessParts(pic.side); S = fresh(); }\n"
    "      if (S.side == null) S.side = pic.side;\n"
    "      const ids = new Set(S.parts.map((p) => p.id));\n"
    "      for (let i = 0; i < CW * CH; i++) if (PX[i] && !ids.has(S.labels[i])) S.labels[i] = 1; // pixels drawn since = ตัว\n"
    "      ccv.classList.toggle('flipx', MX); fcur = 0; hist = [snap()]; hpos = 0; save();\n"
    "      ppIn.checked = !!S.pp; swSync(); rebuild(); drawParts(); drawTable(); setTool('look');\n"
    "    }\n")
rep("    return { W: CW, H: CH, draw, stop, undo:", "    return { get W() { return CW; }, get H() { return CH; }, open, draw, stop, undo:")
# 5) the cut-mode button hands the picture over (main tab: the piece tab goes back to the real picture first)
rep("onclick: () => { cutOn = !cutOn; cutModeB.setAttribute('aria-pressed', String(cutOn));",
    "onclick: () => { if (!cutOn) { if (cur === 'piece') switchTo('main'); CUT.open(compose(), { key: 's364g:' + it.id + ':' + r.id + ':' + (fr ? fi : 's'), oldKey: it.id === 'HL-1' && r.form === 3 && !fr ? 's364e-hl1' : '', "
    "name: it.id + '-f' + (r.form || 1) + (fr ? '-fr' + (fi + 1) : ''), file: r.file, frame: fr ? fi : null, mx: mirX, side: mirX ? 1 : 0, hl1: it.id === 'HL-1' }); } cutOn = !cutOn; cutModeB.setAttribute('aria-pressed', String(cutOn));")
app.write_text(s, encoding='utf-8')
print('patched r7')
