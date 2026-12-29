# set 339zo sample A2: the 339zm popup frame + button, re-coloured as LIGHT plates (same shape, cut, gold line, shadow).
# python s339zo_light.py <preview-set339 dir> <r38port godot dir> <out dir>
import sys, os
PS, G, OUT = sys.argv[1:4]
src = open(os.path.join(PS, 's339zm', 's339zm_bake.py'), encoding='utf8').read()
head, rest = src.split('# 1. shop panel C1', 1)
sys.argv = ['s339zm_bake.py', PS, G, OUT]
exec(head)
# colours of the game's own light theme: panel #f6f9fb → soft #e3ebf0; gold line = light-theme gold, dark enough on white
LIGHT = dict(top='#f6f9fb', bot='#dfe8ee', lightc='#ffffff', light=.05, grain=.35, shade=.10, lit='#c8922a', dim='#a9bfcb', out=0)
for pw in (560,):
    ph = 400 * U
    st = {**WIN, **LIGHT}
    fpl = plate(pw * U, ph, cut_for(ph), K, st)
    save(shadow(fpl, round(2 * SH['win'][2] * K), SH['win']), f'pop_{pw}')
bw, bh = 120 * U, 40 * U
st = l1({**WIN, **LIGHT, 'shade_w': min(WIN.get('shade_w', 12), bh * .2)})
save(plate(bw, bh, 15, K, st), 'btn')
# narrow buttons (< 80 UI, e.g. close): own texture 44 UI wide. The 120-wide one squeezed to ~40 blurs its middle line (mipmap).
sw = 44 * U
save(plate(sw, bh, 15, K, st), 'btn_s')
OUT = os.path.join(os.path.dirname(OUT.rstrip('/')), 'dark'); os.makedirs(OUT, exist_ok=True)
save(plate(sw, bh, 15, K, l1(dict(WIN, shade_w=min(WIN.get('shade_w', 12), bh * .2)))), 'btn_s')
