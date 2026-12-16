# set 364g r8 (sample only): "บันทึกเป็นเฟรม" bakes the cut-out parts + table into a new frames round (owner A2 · E1 F1 G1)
# E1 unstarred (like the clone button) · F1 the editor closes and the hub opens the new round on the frames step
# G1 pad 12/12/12/2 like the clone button (CLONE_PAD) · ms + ไป-กลับ from the cut-mode player · auto-filled holes baked in when เติมรูอัตโนมัติ is on
# frames are written in FILE pixels; a mirrored picture gives a mirrored round (flip), so the hub shows it facing the same way
# usage: python -I r8-patch-bake.py <asset-hub copy folder>   (run AFTER r7-patch-open.py)
import sys, pathlib
root = pathlib.Path(sys.argv[1])
app = root / 'app.js'; css = root / 'style.css'
s = app.read_text(encoding='utf-8')
assert 's364g r7' in s and 's364g r8' not in s, 'run on an r7 copy, once'

def rep(old, new):
    global s
    assert s.count(old) == 1, (s.count(old), old[:80])
    s = s.replace(old, new)

rep("    function open(imgData, pic) {\n",
    "    // s364g r8: บันทึกเป็นเฟรม — one new frames round from the parts + table (E1 unstarred · F1 close + show it · G1 clone pad, player ms / ไป-กลับ, holes baked when on)\n"
    "    const bakeB = h('button', { class: 'pxed-bake', title: 'อบชิ้นส่วนกับตารางเป็นรอบเฟรมใหม่ในขั้นเฟรม (ยังไม่ติดดาว) แล้วปิดหน้าวาด' }, 'บันทึกเป็นเฟรม');\n"
    "    cutTime.firstChild.append(bakeB);\n"
    "    bakeB.onclick = async () => {\n"
    "      stop(); bakeB.disabled = true; bakeB.textContent = 'กำลังบันทึก…';\n"
    "      try {\n"
    "        rebuild(); const [l, t, rr, b] = CLONE_PAD, fw = CW + l + rr, fh = CH + t + b, out = document.createElement('canvas');\n"
    "        out.width = fw * S.N; out.height = fh; const g = out.getContext('2d');\n"
    "        frames.forEach((F, f) => g.putImageData(toID(F.img), f * fw + l, t));\n"
    "        const meta = { cols: S.N, rows: 1, fw, fh, n: S.N, ms: S.ms, pad: [...CLONE_PAD] }; if (S.pp) meta.pingpong = true;\n"
    "        const holes = frames.reduce((a, F) => a + F.filled.length, 0), f = r.form || 1;\n"
    "        const note = `ตัดชิ้น · ขยับ จาก${fr ? `เฟรม ${fi + 1} ของชุด` : 'ภาพนิ่ง'} ${fmtDate(r.t)} · ${S.parts.length} ชิ้น · ${S.N} เฟรม · ${S.ms} ms${S.pp ? ' · ไป-กลับ' : ''}${S.fill ? ` · เติมรู ${holes} จุด` : ''}`;\n"
    "        const nr = await saveSheet(it, f, out, meta, `cut_${S.N}_from_${PIC.name}.png`, note, MX, false);\n"
    "        toast(`บันทึกเป็น ${S.N} เฟรมแล้ว (ยังไม่ติดดาว)`);\n"
    "        close(); if (dlg.open) return; // the owner kept the editor open (unsaved drawing) — the round is saved anyway\n"
    "        ui.step = 'frames'; ui.form = f; ui.sel = nr.id; render();\n"
    "      } catch (e) { toast('บันทึกเป็นเฟรมไม่ได้: ' + e.message); }\n"
    "      finally { bakeB.disabled = false; bakeB.textContent = 'บันทึกเป็นเฟรม'; }\n"
    "    };\n"
    "    function open(imgData, pic) {\n")
app.write_text(s, encoding='utf-8')
css.write_text(css.read_text(encoding='utf-8') + r"""
/* ---- s364g r8: บันทึกเป็นเฟรม at the end of the player row */
.pxed-cuttime .pxed-bake { margin-left: 8px; border-color: #ffd34d99; color: #ffd34d; }
.pxed-cuttime .pxed-bake:hover, .pxed-cuttime .pxed-bake:focus-visible { background: #ffd34d1a; }
""", encoding='utf-8')
print('patched r8')
