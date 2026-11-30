# set 321 (set 307 cont.): info box (round / gold / hearts) = an existing GPT piece as a 9-slice (owner: reuse, no new GPT), crest removed (D3).
# usage: python s321info-patch.py <g286>   (after s321bench; backup r43.gd.s321info)
# env S321INFO: a = bench socket A (navy + double gold trim, default) · b = bench tray B (grey rim) · 0 = r45 code panel + crest
import shutil, sys
g = sys.argv[1]
p = f'{g}/scripts/ui/r43.gd'; src = open(p, encoding='utf-8').read(); shutil.copy(p, p + '.s321info')
def rep(old, new):
    global src
    assert src.count(old) == 1, old[:60]; src = src.replace(old, new)
rep('''	if nm == "":   # r45 B4: the info panel (round / gold / hearts)
		panel(ci, r, K, 1.0, "#142A33", "#0C171D")
''', '''	if nm == "":   # r45 B4: the info panel (round / gold / hearts)
		var iv := OS.get_environment("S321INFO")
		if iv == "b":   # set 321: GPT tray B, same scale as the bench tray, no crest (D3)
			_nine(ci, _tex("bench_tray"), r, 64.0, 0.139, Color.WHITE)
			return
		if iv != "0":   # set 321: GPT socket A, same scale as the bench sockets, no crest (D3)
			_nine(ci, _tex("bench_socket"), r, 34.0, 0.24, Color.WHITE)
			return
		panel(ci, r, K, 1.0, "#142A33", "#0C171D")
''')
open(p, 'w', encoding='utf-8', newline='\n').write(src)
print('s321info ok')
